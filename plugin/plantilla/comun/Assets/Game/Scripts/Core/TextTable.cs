using System;
using System.Collections.Generic;

namespace Game.Core
{
    /// <summary>The texts of one language: one "key = text" per line. Lines that start with ; are notes.</summary>
    public sealed class TextTable
    {
        private readonly Dictionary<string, string> _entries = new Dictionary<string, string>();

        public IReadOnlyCollection<string> Keys => _entries.Keys;

        public static TextTable Parse(string source)
        {
            var table = new TextTable();
            string[] lines = source.TrimStart('\uFEFF').Split('\n');
            for (int i = 0; i < lines.Length; i++)
            {
                string line = lines[i].Trim();
                if (line.Length == 0 || line[0] == ';') continue;
                int split = line.IndexOf('=');
                if (split <= 0) throw new FormatException($"Line {i + 1} is not 'key = text': {line}");
                string key = line.Substring(0, split).Trim();
                if (table._entries.ContainsKey(key)) throw new FormatException($"Line {i + 1} repeats the key {key}");
                table._entries.Add(key, line.Substring(split + 1).Trim().Replace("\\n", "\n"));
            }

            return table;
        }

        /// <summary>A missing key is shown on screen, so it is easy to notice and never stops the game.</summary>
        public string Get(string key) => _entries.TryGetValue(key, out string text) ? text : $"[{key}]";
    }
}
