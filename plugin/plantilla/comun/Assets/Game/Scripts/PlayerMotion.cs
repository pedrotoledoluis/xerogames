using Game.Core;
using UnityEngine;

namespace Game
{
    /// <summary>
    /// Puts the numbers of BodyMotion on the model. The pivot is on the floor, between the feet, and only the look moves:
    /// the body that collides stays still. A model with a skeleton can replace this later.
    /// </summary>
    public sealed class PlayerMotion : MonoBehaviour
    {
        /// <summary>Parent of the model. The scene builder fills it.</summary>
        public Transform pivot;
        private readonly BodyMotion _motion = new BodyMotion();

        public void Hit() => _motion.Hit();
        public void Win() => _motion.Win();

        public void Step(GameConfig game, float walking, float seconds)
        {
            _motion.Step(seconds, walking, game.breath, game.swayDegrees, game.hitDegrees, game.winJump);
            pivot.localPosition = new Vector3(0f, _motion.Height, 0f);
            pivot.localRotation = Quaternion.Euler(_motion.Lean, 0f, _motion.Sway);
            pivot.localScale = new Vector3(1f, _motion.Stretch, 1f);
        }
    }
}
