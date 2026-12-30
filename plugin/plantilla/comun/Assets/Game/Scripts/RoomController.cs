using Game.Core;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace Game
{
    public enum RoomPhase { Title, Leaving, Zones, Playing, Paused, Ended }

    /// <summary>
    /// What every type of game shares: title, pause, list of zones, end, sound and the texts on screen. How the room is
    /// played belongs to its RoomMode. The scene builder fills every public field.
    /// </summary>
    public sealed class RoomController : MonoBehaviour
    {
        /// <summary>Set before loading a scene from the demo list or a retry, which skip the title.</summary>
        private static bool s_startAtOnce;

        public GameConfig game;
        public RoomConfig config;
        public string zone;
        public PlayerMover player;
        public PlayerMotion motion;
        public RoomMode mode;
        /// <summary>Null when the room has no exit.</summary>
        public RoomExit exit;
        public AudioSource effects;
        public AudioSource background;

        private GameText _text;
        private GUIStyle _title;
        private GUIStyle _body;

        public IGameInput Input { get; set; }
        public RoomPhase Phase { get; private set; }

        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.SubsystemRegistration)]
        private static void ResetStatics() => s_startAtOnce = false;

        private void Awake()
        {
            Input = new DeviceInput();
            mode.Begin();
            _text = new GameText(game.languages);
            Phase = s_startAtOnce ? RoomPhase.Playing : RoomPhase.Title;
            s_startAtOnce = false;
        }

        private void Start()
        {
            background.clip = game.Sound("ambience");
            if (background.clip == null) return;
            background.loop = true;
            background.volume = game.background;
            background.Play();
        }

        private void Update()
        {
            float walking = 0f;
            switch (Phase)
            {
                case RoomPhase.Title:
                    if (Input.LanguagePressed) _text.Next();
                    if (Input.DemoPressed) Phase = RoomPhase.Zones;
                    else if (Input.ConfirmPressed) Phase = RoomPhase.Playing;
                    else if (Input.BackPressed) Phase = RoomPhase.Leaving;
                    break;
                case RoomPhase.Leaving:
                    // Closing at once would look like a crash.
                    if (Input.ConfirmPressed) Application.Quit();
                    else if (Input.BackPressed) Phase = RoomPhase.Title;
                    break;
                case RoomPhase.Zones:
                    int choice = Input.Choice;
                    if (choice >= 0 && choice < game.zones.Length) Load(game.zones[choice]);
                    else if (Input.BackPressed) Phase = RoomPhase.Title;
                    break;
                case RoomPhase.Playing:
                    if (Input.BackPressed) Phase = RoomPhase.Paused;
                    else
                    {
                        walking = Input.Move.magnitude;
                        PlayFrame();
                    }

                    break;
                case RoomPhase.Paused:
                    if (Input.ConfirmPressed || Input.BackPressed) Phase = RoomPhase.Playing;
                    else if (Input.DemoPressed) Phase = RoomPhase.Zones;
                    break;
                case RoomPhase.Ended:
                    if (Input.ConfirmPressed) Load(zone);
                    else if (Input.DemoPressed) Phase = RoomPhase.Zones;
                    break;
            }

            if (Phase != RoomPhase.Paused) motion.Step(game, walking, Time.deltaTime);
        }

        private void PlayFrame()
        {
            mode.Move(Time.deltaTime);
            mode.Step(Time.deltaTime);
            if (mode.Outcome == RoomOutcome.Playing) return;
            Phase = RoomPhase.Ended;
            bool won = mode.Outcome == RoomOutcome.Won;
            if (won) motion.Win();
            Play(won ? "win" : "lose");
        }

        /// <summary>True when something is at most that many metres from the character, seen from above.</summary>
        public bool Near(Transform other, float distance)
        {
            Vector3 gap = other.position - player.transform.position;
            gap.y = 0f;
            return gap.sqrMagnitude <= distance * distance;
        }

        /// <summary>Plays a sound of Assets/Game/Audio by its file name.</summary>
        public void Play(string sound)
        {
            AudioClip clip = game.Sound(sound);
            if (clip != null) effects.PlayOneShot(clip, game.effects);
        }

        private static void Load(string scene)
        {
            s_startAtOnce = true;
            SceneManager.LoadScene(scene);
        }

        /// <summary>Plain texts for the first version. They only draw; the keys are read in Update.</summary>
        private void OnGUI()
        {
            _title ??= new GUIStyle(GUI.skin.label) { fontSize = 48, alignment = TextAnchor.MiddleCenter, fontStyle = FontStyle.Bold };
            _body ??= new GUIStyle(GUI.skin.label) { fontSize = 24, alignment = TextAnchor.UpperCenter, wordWrap = true };
            float scale = Screen.height / 720f;
            float width = Screen.width / scale;
            GUI.matrix = Matrix4x4.Scale(new Vector3(scale, scale, 1f));

            if (Phase == RoomPhase.Playing)
            {
                Band(width, 12f, mode.Hud(_text));
                Band(width, 656f, mode.Hint(_text));
                return;
            }

            Shade(new Rect(0f, 0f, width, 720f));
            string title = Phase switch
            {
                RoomPhase.Leaving => _text["leave.title"],
                RoomPhase.Zones => _text["zones.title"],
                RoomPhase.Paused => _text["pause.title"],
                RoomPhase.Ended => _text[mode.Outcome == RoomOutcome.Won ? "end.won" : "end.lost"],
                _ => _text["game.title"],
            };
            string body = Phase switch
            {
                RoomPhase.Leaving => _text["leave.help"],
                RoomPhase.Zones => ZoneList(),
                RoomPhase.Paused => _text["pause.help"],
                RoomPhase.Ended => _text["end.help"],
                _ => _text["title.help"],
            };
            GUI.Label(new Rect(0f, 180f, width, 80f), title, _title);
            GUI.Label(new Rect(width * 0.15f, 290f, width * 0.7f, 380f), body, _body);
        }

        /// <summary>One line on a dark band, so it can be read over any room.</summary>
        private void Band(float width, float top, string text)
        {
            if (string.IsNullOrEmpty(text)) return;
            float size = Mathf.Min(_body.CalcSize(new GUIContent(text)).x + 48f, width);
            Shade(new Rect((width - size) / 2f, top, size, 48f));
            GUI.Label(new Rect(0f, top + 6f, width, 40f), text, _body);
        }

        private static void Shade(Rect area)
        {
            GUI.color = new Color(0f, 0f, 0f, 0.7f);
            GUI.DrawTexture(area, Texture2D.whiteTexture);
            GUI.color = Color.white;
        }

        private string ZoneList()
        {
            string list = string.Empty;
            for (int i = 0; i < game.zones.Length; i++) list += $"{i + 1}. {_text["zone." + game.zones[i]]}\n";
            return list + "\n" + _text["zones.help"];
        }
    }
}
