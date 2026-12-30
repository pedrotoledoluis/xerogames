using System;
using System.Collections;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using Game.Core;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace Game.Autopilot
{
    /// <summary>
    /// Plays one room alone, takes pictures and writes a report. It only exists in builds with GAME_AUTOPILOT.
    /// Arguments: -autopilot win|lose -zone &lt;zone&gt; -shots &lt;folder&gt;, and -measure to play at the resolution of the
    /// screen, without pictures. -burst &lt;second&gt; takes pictures one after another from that second of play, to look at the
    /// movement. Exit code 0 means that it got that ending without errors.
    /// </summary>
    public sealed class AutopilotDriver : MonoBehaviour, IGameInput
    {
        private const float Cell = 0.25f;
        private const float BodyRadius = 0.35f;
        private const float PictureLimit = 5f;
        private const int BurstPictures = 12;
        private const float BurstStep = 1f / 12f;

        /// <summary>The plan for each mode. Types add theirs; a mode without one gets WalkPlan.</summary>
        public static readonly Dictionary<Type, Func<BotPlan>> Plans = new Dictionary<Type, Func<BotPlan>>();

        private bool _lose;
        private bool _measure;
        private bool _finished;
        private string _folder;
        private string _name;
        private BotPlan _plan;
        private int _planFrame = -2;
        private float _burstAt = -1f;
        private int _errors;
        private float _slowest;
        private float _loadSeconds;
        private int _frames;
        private float _seconds;
        private string _firstError = string.Empty;
        private readonly List<string> _shots = new List<string>();

        private Bounds _floor;
        private bool[,] _blocked;
        private bool _planned;
        private (int x, int y) _from;
        private (int x, int y) _to;
        private Vector3 _next;

        public RoomController Room { get; private set; }
        public Vector2 Move { get; private set; }
        public bool ConfirmPressed { get; private set; }
        public bool DemoPressed => false;
        public bool LanguagePressed => false;
        public bool BackPressed => false;
        public bool UsePressed => IsFresh && _plan.UsePressed;
        public bool AltPressed => IsFresh && _plan.AltPressed;
        /// <summary>The plan runs after Update, so a press belongs to the next frame and no other.</summary>
        private bool IsFresh => _plan != null && Time.frameCount == _planFrame + 1;
        public int Choice => -1;

        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
        private static void Boot()
        {
            string mode = Argument("-autopilot");
            if (mode == null) return;
            var driver = new GameObject("Autopilot").AddComponent<AutopilotDriver>();
            DontDestroyOnLoad(driver.gameObject);
            driver._lose = mode == "lose";
            driver._folder = Argument("-shots") ?? Application.persistentDataPath;
            driver._measure = Array.IndexOf(Environment.GetCommandLineArgs(), "-measure") >= 0;
            driver._name = $"{Argument("-zone") ?? SceneManager.GetActiveScene().name}-{(driver._lose ? "lose" : "win")}";
            if (Argument("-burst") is string second) driver._burstAt = float.Parse(second, CultureInfo.InvariantCulture);
            Application.logMessageReceived += driver.OnLog;
            AudioListener.volume = 0f;
            // Only here: the version for people keeps vSync, which would hide the real speed.
            QualitySettings.vSyncCount = 0;
            Application.targetFrameRate = -1;
        }

        private static string Argument(string name)
        {
            string[] arguments = Environment.GetCommandLineArgs();
            int index = Array.IndexOf(arguments, name);
            return index >= 0 && index + 1 < arguments.Length ? arguments[index + 1] : null;
        }

        private IEnumerator Start()
        {
            Application.runInBackground = true;
            if (_measure) Screen.SetResolution(Display.main.systemWidth, Display.main.systemHeight, FullScreenMode.FullScreenWindow);
            Directory.CreateDirectory(_folder);
            string zone = Argument("-zone");
            if (zone != null && SceneManager.GetActiveScene().name != zone) yield return SceneManager.LoadSceneAsync(zone);
            Room = FindAnyObjectByType<RoomController>();
            if (Room == null)
            {
                Debug.LogError("The scene has no RoomController.");
                Finish(false);
                yield break;
            }

            _loadSeconds = Time.realtimeSinceStartup;
            _plan = Plans.TryGetValue(Room.mode.GetType(), out Func<BotPlan> make) ? make() : new WalkPlan();
            _plan.Driver = this;
            if (_lose && !_plan.CanLose)
            {
                Debug.LogError("This game has no way to lose yet.");
                Finish(false);
                yield break;
            }

            Room.Input = this;
            yield return new WaitForSecondsRealtime(1f);
            MapRoom();
            yield return Shot("title");
            ConfirmPressed = true;
            yield return new WaitUntil(() => Room.Phase == RoomPhase.Playing);
            ConfirmPressed = false;
            yield return null;
            yield return Shot("start");

            float deadline = Time.time + _plan.TimeLimit;
            int shown = 0;
            while (Room.Phase == RoomPhase.Playing && Time.time < deadline)
            {
                if (_burstAt >= 0f && _seconds >= _burstAt) yield return Burst();
                if (Room.Phase != RoomPhase.Playing) break;
                StepPlan();
                _frames++;
                _seconds += Time.unscaledDeltaTime;
                _slowest = Mathf.Max(_slowest, Time.unscaledDeltaTime);
                if (_plan.Progress > shown)
                {
                    shown = _plan.Progress;
                    yield return Shot($"progress-{shown}");
                }

                yield return null;
            }

            Move = Vector2.zero;
            yield return new WaitForSecondsRealtime(0.5f);
            yield return Shot("end");
            yield return WaitForShots();
            Finish(Room.mode.Outcome == (_lose ? RoomOutcome.Lost : RoomOutcome.Won));
        }

        private void StepPlan()
        {
            Move = _plan.Step(_lose);
            _planFrame = Time.frameCount;
        }

        /// <summary>Direction of the next step towards a point, around the objects of the room.</summary>
        public Vector2 Towards(Vector3 target)
        {
            Vector3 here = Room.player.transform.position;
            Vector3 next = NextPoint(here, target);
            var direction = new Vector2(next.x - here.x, next.z - here.z);
            return direction.sqrMagnitude < 0.0001f ? Vector2.zero : direction.normalized;
        }

        /// <summary>Marks once per room where the body does not fit. Objects that move have no collider.</summary>
        private void MapRoom()
        {
            _floor = GameObject.Find("Floor").GetComponent<Collider>().bounds;
            _blocked = new bool[Mathf.CeilToInt(_floor.size.x / Cell), Mathf.CeilToInt(_floor.size.z / Cell)];
            for (int x = 0; x < _blocked.GetLength(0); x++)
            {
                for (int y = 0; y < _blocked.GetLength(1); y++) _blocked[x, y] = IsBlocked(Center(_floor, x, y));
            }
        }

        /// <summary>A new way is only searched when the bot or its target is in another cell, so the measured speed is that of the game.</summary>
        private Vector3 NextPoint(Vector3 here, Vector3 target)
        {
            (int x, int y) from = CellOf(here);
            (int x, int y) to = CellOf(target);
            if (_planned && from == _from && to == _to) return _next;
            _planned = true;
            _from = from;
            _to = to;
            _next = Plan(here, target);
            return _next;
        }

        private Vector3 Plan(Vector3 here, Vector3 target)
        {
            List<(int x, int y)> path = GridPath.Find(_blocked, NearestFree(_blocked, _floor, here), NearestFree(_blocked, _floor, target));
            if (path == null || path.Count < 2) return target;
            (int x, int y) step = path[Mathf.Min(2, path.Count - 1)];
            // Near the corner of an object the closest cell is safer than a diagonal.
            if (path.Count > 2 && path[0].x != step.x && path[0].y != step.y) step = path[1];
            return Center(_floor, step.x, step.y);
        }

        private (int x, int y) CellOf(Vector3 point) =>
            (Mathf.FloorToInt((point.x - _floor.min.x) / Cell), Mathf.FloorToInt((point.z - _floor.min.z) / Cell));

        private bool IsBlocked(Vector3 point)
        {
            foreach (Collider other in Physics.OverlapSphere(point + Vector3.up * 0.5f, BodyRadius))
            {
                if (other.gameObject != Room.player.gameObject) return true;
            }

            return false;
        }

        private static Vector3 Center(Bounds floor, int x, int y) =>
            new Vector3(floor.min.x + (x + 0.5f) * Cell, 0f, floor.min.z + (y + 0.5f) * Cell);

        private static (int x, int y) NearestFree(bool[,] blocked, Bounds floor, Vector3 point)
        {
            (int x, int y) best = (0, 0);
            float closest = float.MaxValue;
            for (int x = 0; x < blocked.GetLength(0); x++)
            {
                for (int y = 0; y < blocked.GetLength(1); y++)
                {
                    if (blocked[x, y]) continue;
                    Vector3 gap = Center(floor, x, y) - point;
                    gap.y = 0f;
                    if (gap.sqrMagnitude >= closest) continue;
                    closest = gap.sqrMagnitude;
                    best = (x, y);
                }
            }

            return best;
        }

        private IEnumerator Shot(string label)
        {
            // Pictures take time, so the run that measures the speed takes none.
            if (_measure) yield break;
            string path = Path.Combine(_folder, $"{_name}-{label}.png");
            File.Delete(path);
            _shots.Add(path);
            yield return new WaitForEndOfFrame();
            ScreenCapture.CaptureScreenshot(path);
            yield return null;
        }

        /// <summary>Each picture is the same slice of game time after the one before, however long it takes to save it.</summary>
        private IEnumerator Burst()
        {
            _burstAt = -1f;
            Time.captureDeltaTime = BurstStep;
            for (int i = 1; i <= BurstPictures && Room.Phase == RoomPhase.Playing; i++)
            {
                StepPlan();
                yield return Shot($"frame-{i:00}");
            }

            Time.captureDeltaTime = 0f;
        }

        /// <summary>Unity writes the pictures later, so quitting at once can lose the last one.</summary>
        private IEnumerator WaitForShots()
        {
            float limit = Time.realtimeSinceStartup + PictureLimit;
            foreach (string path in _shots)
            {
                while (!IsWritten(path) && Time.realtimeSinceStartup < limit) yield return null;
                if (!IsWritten(path)) Debug.LogError($"The picture was not written: {Path.GetFileName(path)}");
            }
        }

        private static bool IsWritten(string path)
        {
            if (!File.Exists(path)) return false;
            try
            {
                using FileStream file = File.Open(path, FileMode.Open, FileAccess.Read, FileShare.None);
                return file.Length > 0;
            }
            catch (IOException)
            {
                return false;
            }
        }

        private void OnLog(string message, string stack, LogType type)
        {
            if (type != LogType.Error && type != LogType.Exception && type != LogType.Assert) return;
            _errors++;
            if (string.IsNullOrEmpty(_firstError)) _firstError = message;
            // An exception can stop the routine that plays, and then nobody would close the game.
            if (type == LogType.Exception) Finish(false);
        }

        private void Finish(bool reached)
        {
            if (_finished) return;
            _finished = true;
            var report = new Report
            {
                zone = Room != null ? Room.zone : string.Empty,
                mode = _lose ? "lose" : "win",
                reached = reached,
                progress = _plan?.Progress ?? 0,
                goal = _plan?.Goal ?? 0,
                details = _plan?.Details ?? string.Empty,
                roomWidth = _floor.size.x,
                roomDepth = _floor.size.z,
                loadSeconds = _loadSeconds,
                seconds = _seconds,
                screenWidth = Screen.width,
                screenHeight = Screen.height,
                averageFps = _seconds > 0f ? _frames / _seconds : 0f,
                slowestFrameMs = _slowest * 1000f,
                errors = _errors,
                firstError = _firstError,
            };
            Directory.CreateDirectory(_folder);
            File.WriteAllText(Path.Combine(_folder, $"autopilot-{_name}{(_measure ? "-pantalla" : string.Empty)}.json"), JsonUtility.ToJson(report, true));
            Application.Quit(reached && _errors == 0 ? 0 : 1);
        }

        [Serializable]
        private sealed class Report
        {
            public string zone;
            public string mode;
            public bool reached;
            public int progress;
            public int goal;
            public string details;
            public float roomWidth;
            public float roomDepth;
            public float loadSeconds;
            public float seconds;
            public int screenWidth;
            public int screenHeight;
            public float averageFps;
            public float slowestFrameMs;
            public int errors;
            public string firstError;
        }
    }
}
