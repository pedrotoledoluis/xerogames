using Game.Core;
using UnityEngine;

namespace Game
{
    /// <summary>The current language. The choice is saved.</summary>
    public sealed class GameText
    {
        private const string SavedLanguage = "language";
        private readonly TextAsset[] _files;
        private TextTable _table;
        private int _index;

        public GameText(TextAsset[] files)
        {
            _files = files;
            string saved = PlayerPrefs.GetString(SavedLanguage, "es");
            _index = Mathf.Max(0, System.Array.FindIndex(files, file => file.name == saved));
            _table = TextTable.Parse(files[_index].text);
        }

        public string this[string key] => _table.Get(key);

        public void Next()
        {
            _index = (_index + 1) % _files.Length;
            _table = TextTable.Parse(_files[_index].text);
            PlayerPrefs.SetString(SavedLanguage, _files[_index].name);
        }
    }
}
