using System;

namespace Game.Core
{
    /// <summary>
    /// The rules of one room: pick everything up, do not lose all the health, leave through the exit.
    /// It knows nothing about Unity, so the tests run in milliseconds.
    /// </summary>
    public sealed class RoomRules
    {
        private readonly float _safeSeconds;
        private float _safeUntil = float.NegativeInfinity;

        public RoomRules(int pickups, int health, float safeSeconds)
        {
            if (pickups < 0) throw new ArgumentOutOfRangeException(nameof(pickups));
            if (health <= 0) throw new ArgumentOutOfRangeException(nameof(health));
            Pickups = pickups;
            Health = health;
            MaxHealth = health;
            _safeSeconds = Math.Max(0f, safeSeconds);
        }

        public int Pickups { get; }
        public int Collected { get; private set; }
        public int Health { get; private set; }
        public int MaxHealth { get; }
        public RoomOutcome Outcome { get; private set; } = RoomOutcome.Playing;
        public bool ExitOpen => Collected >= Pickups;

        public bool Collect()
        {
            if (Outcome != RoomOutcome.Playing || ExitOpen) return false;
            Collected++;
            return true;
        }

        /// <summary>Takes one point of health, unless the last hit was a moment ago.</summary>
        public bool Hit(float now)
        {
            if (Outcome != RoomOutcome.Playing || now < _safeUntil) return false;
            _safeUntil = now + _safeSeconds;
            Health--;
            if (Health == 0) Outcome = RoomOutcome.Lost;
            return true;
        }

        public bool TryLeave()
        {
            if (Outcome != RoomOutcome.Playing || !ExitOpen) return false;
            Outcome = RoomOutcome.Won;
            return true;
        }
    }
}
