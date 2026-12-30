using UnityEngine;

namespace Game
{
    /// <summary>A danger that walks between two points.</summary>
    public sealed class Hazard : MonoBehaviour
    {
        public Vector3 from;
        public Vector3 to;
        private bool _returning;

        public void Step(float speed, float seconds)
        {
            Vector3 goal = _returning ? from : to;
            transform.position = Vector3.MoveTowards(transform.position, goal, speed * seconds);
            if ((transform.position - goal).sqrMagnitude < 0.0001f) _returning = !_returning;
        }
    }
}
