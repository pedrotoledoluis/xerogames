using System;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEngine;

namespace Game.EditorTools
{
    /// <summary>
    /// Builds the Windows game. -buildOutput &lt;path&gt; is the version for people and -autopilotOutput &lt;path&gt; the one with
    /// the QA bot, which must never be downloaded by anybody. With both, both are built.
    /// </summary>
    public static class PlayerBuild
    {
        [MenuItem("Game/Build for Windows")]
        public static void Windows()
        {
            string bot = Argument("-autopilotOutput");
            string people = Argument("-buildOutput") ?? (bot == null ? "Builds/Windows/Game.exe" : null);
            SceneBuilder.BuildAll();
            if (bot != null)
            {
                // Windows remembers the size of the window by the name of the game, so the bot uses another one.
                string name = PlayerSettings.productName;
                PlayerSettings.productName = name + " Bot";
                try { Build(bot, "GAME_AUTOPILOT"); }
                finally { PlayerSettings.productName = name; }
            }

            if (people != null) Build(people);
        }

        private static string Argument(string name)
        {
            string[] arguments = Environment.GetCommandLineArgs();
            int index = Array.IndexOf(arguments, name);
            return index >= 0 && index + 1 < arguments.Length ? arguments[index + 1] : null;
        }

        private static void Build(string output, params string[] defines)
        {
            Directory.CreateDirectory(Path.GetDirectoryName(Path.GetFullPath(output)));
            BuildReport report = BuildPipeline.BuildPlayer(new BuildPlayerOptions
            {
                scenes = EditorBuildSettings.scenes.Select(scene => scene.path).ToArray(),
                locationPathName = output,
                target = BuildTarget.StandaloneWindows64,
                extraScriptingDefines = defines,
            });

            BuildSummary summary = report.summary;
            Debug.Log($"Build {summary.result}: {summary.totalSize / (1024 * 1024)} MB, {summary.totalErrors} errors, {summary.totalWarnings} warnings");
            if (summary.result != BuildResult.Succeeded) throw new InvalidOperationException("Build Failed. The log explains why.");
        }
    }
}
