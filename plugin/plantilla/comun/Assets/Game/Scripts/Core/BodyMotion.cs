using System;

namespace Game.Core
{
    /// <summary>
    /// Moves a figure without a skeleton: it breathes, sways when it walks, leans back when it is hit and jumps when it
    /// wins. It only gives numbers; PlayerMotion puts them on the model.
    /// </summary>
    public sealed class BodyMotion
    {
        public const float HitSeconds = 0.4f;
        private const float BreathsPerSecond = 0.4f;
        private const float StepsPerSecond = 2.2f;
        private const float JumpsPerSecond = 1.6f;
        /// <summary>How fast walking starts and stops: 8 means about an eighth of a second.</summary>
        private const float Blend = 8f;

        private float _time;
        private float _walk;
        private float _stride;
        private float _hitLeft;
        private float _won = -1f;

        /// <summary>Metres above the floor. Never negative, so the feet do not sink.</summary>
        public float Height { get; private set; }
        /// <summary>Degrees towards the front.</summary>
        public float Lean { get; private set; }
        /// <summary>Degrees to the side.</summary>
        public float Sway { get; private set; }
        /// <summary>Factor for the height of the figure. 1 is its real size.</summary>
        public float Stretch { get; private set; } = 1f;

        public void Hit() => _hitLeft = HitSeconds;

        public void Win()
        {
            if (_won < 0f) _won = 0f;
        }

        /// <param name="seconds">Time since the last call.</param>
        /// <param name="walking">0 standing, 1 full speed.</param>
        /// <param name="breath">Part of the height that it grows and shrinks when it stands.</param>
        /// <param name="swayDegrees">Turn to each side when it walks.</param>
        /// <param name="hitDegrees">Turn to the back when it is hit.</param>
        /// <param name="jump">Metres of the jump when it wins.</param>
        public void Step(float seconds, float walking, float breath, float swayDegrees, float hitDegrees, float jump)
        {
            _time += seconds;
            _walk += (Math.Min(1f, Math.Max(0f, walking)) - _walk) * Math.Min(1f, Blend * seconds);
            _stride += seconds * StepsPerSecond * _walk;

            float side = Wave(_stride * 0.5f);
            Stretch = 1f + breath * Wave(_time * BreathsPerSecond) * (1f - _walk);
            Sway = swayDegrees * side * _walk;
            Lean = swayDegrees * 0.6f * _walk;
            Height = 0.03f * Math.Abs(side) * _walk;

            if (_hitLeft > 0f)
            {
                _hitLeft = Math.Max(0f, _hitLeft - seconds);
                Lean -= hitDegrees * _hitLeft / HitSeconds;
            }

            if (_won < 0f) return;
            _won += seconds;
            Height += jump * Math.Abs(Wave(_won * JumpsPerSecond * 0.5f));
        }

        private static float Wave(float turns) => (float)Math.Sin(turns * 2.0 * Math.PI);
    }
}
