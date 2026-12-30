using UnityEngine;

namespace Game
{
    /// <summary>The way out. It changes its look when it opens. The scene builder fills it.</summary>
    public sealed class RoomExit : MonoBehaviour
    {
        public Renderer[] renderers;
        public Material openMaterial;

        public void Open()
        {
            foreach (Renderer part in renderers) part.sharedMaterial = openMaterial;
        }
    }
}
