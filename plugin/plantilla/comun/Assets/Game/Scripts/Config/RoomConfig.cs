using UnityEngine;

namespace Game
{
    /// <summary>The numbers of one room that every type of game uses. A type keeps its own numbers in its own config.</summary>
    [CreateAssetMenu(menuName = "Game/Room config")]
    public sealed class RoomConfig : ScriptableObject
    {
        [Tooltip("Metres per second.")] public float playerSpeed = 3.6f;
        [Tooltip("Degrees per second.")] public float turnSpeed = 720f;
        [Tooltip("Metres.")] public float exitRadius = 1.2f;
    }
}
