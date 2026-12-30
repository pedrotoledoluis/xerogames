using UnityEngine;

namespace Game
{
    /// <summary>The numbers of one action room that can be tuned without touching code.</summary>
    [CreateAssetMenu(menuName = "Game/Action config")]
    public sealed class ActionConfig : ScriptableObject
    {
        [Min(1)] public int health = 3;
        [Tooltip("Seconds without damage after a hit.")] public float safeSeconds = 1.5f;
        [Tooltip("Metres per second.")] public float hazardSpeed = 1.6f;
        [Tooltip("Distance in metres that counts as a hit.")] public float hazardRadius = 0.75f;
        [Tooltip("Metres.")] public float pickupRadius = 0.8f;
    }
}
