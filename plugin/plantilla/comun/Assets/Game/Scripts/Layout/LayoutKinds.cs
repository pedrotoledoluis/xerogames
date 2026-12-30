using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using UnityEngine;

namespace Game
{
    /// <summary>
    /// The kinds of object that a layout may use. They are in Assets/Game/Kinds: common.json for every game, and one file
    /// more for each type. When two files name the same kind, the one of the type wins. Tools/blender/layout.py reads the
    /// same files, so art and game always agree.
    /// </summary>
    public sealed class LayoutKinds
    {
        private const string Folder = "Assets/Game/Kinds";
        private const string Common = "common.json";
        private readonly Dictionary<string, LayoutKind> _kinds = new Dictionary<string, LayoutKind>();

        /// <summary>Only for the editor and the tests: a finished game does not carry these files.</summary>
        public static LayoutKinds Read()
        {
            var all = new LayoutKinds();
            foreach (string path in Directory.GetFiles(Folder, "*.json").OrderBy(path => Path.GetFileName(path) != Common).ThenBy(path => path, StringComparer.Ordinal))
            {
                foreach (LayoutKind kind in JsonUtility.FromJson<KindFile>(File.ReadAllText(path)).kinds) all._kinds[kind.kind] = kind;
            }

            return all;
        }

        public bool IsSolid(string kind) => _kinds.TryGetValue(kind, out LayoutKind found) && found.solid;

        public List<string> Problems(RoomLayout layout)
        {
            var problems = layout.objects.Where(item => !_kinds.ContainsKey(item.kind)).Select(item => $"{item.name}: unknown kind '{item.kind}'").ToList();
            foreach (LayoutKind kind in _kinds.Values)
            {
                int count = layout.objects.Count(item => item.kind == kind.kind);
                if (count < kind.min) problems.Add($"there must be at least {kind.min} of kind {kind.kind}");
                if (kind.max > 0 && count > kind.max) problems.Add($"there must be at most {kind.max} of kind {kind.kind}");
            }

            return problems;
        }

        [Serializable]
        private sealed class KindFile
        {
            public LayoutKind[] kinds;
        }
    }

    [Serializable]
    public sealed class LayoutKind
    {
        public string kind;
        /// <summary>Stops the character.</summary>
        public bool solid;
        public int min;
        /// <summary>0 means without limit.</summary>
        public int max;
        /// <summary>Metres from which the character has to be able to get close. 0 means that it does not matter.</summary>
        public float reach;
        /// <summary>Fields of three numbers that this kind also needs, such as patrol.</summary>
        public string[] vectors;
    }
}
