using UnityEngine;

namespace Game
{
    /// <summary>What all rooms share. The scene builder fills the lists; the volumes are tuned by hand.</summary>
    [CreateAssetMenu(menuName = "Game/Game config")]
    public sealed class GameConfig : ScriptableObject
    {
        [Header("Filled by the scene builder")]
        public TextAsset[] languages;
        public string[] zones;
        [Tooltip("Every sound of Assets/Game/Audio. The code asks for them by file name.")] public AudioClip[] sounds;

        [Header("Volumes")]
        [Range(0f, 1f)] public float effects = 0.8f;
        [Range(0f, 1f)] public float background = 0.35f;

        [Header("Motion of the character")]
        [Tooltip("Part of the height that it grows and shrinks when it stands.")] [Range(0f, 0.1f)] public float breath = 0.02f;
        [Tooltip("Degrees to each side when it walks.")] [Range(0f, 25f)] public float swayDegrees = 7f;
        [Tooltip("Degrees to the back when it is hit.")] [Range(0f, 60f)] public float hitDegrees = 28f;
        [Tooltip("Metres of the jump when it wins.")] [Range(0f, 1f)] public float winJump = 0.3f;

        /// <summary>The sound with that file name, or null. A game without sounds still works.</summary>
        public AudioClip Sound(string file) => System.Array.Find(sounds, clip => clip != null && clip.name == file);
    }
}
