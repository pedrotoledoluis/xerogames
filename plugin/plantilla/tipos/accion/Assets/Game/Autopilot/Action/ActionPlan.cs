using UnityEngine;

namespace Game.Autopilot
{
    /// <summary>Collects the closest item, then leaves. To lose, it walks into the danger.</summary>
    public sealed class ActionPlan : BotPlan
    {
        private ActionMode Mode => (ActionMode)Driver.Room.mode;

        public override bool CanLose => Mode.hazards.Length > 0;
        public override int Progress => Mode.Rules.Collected;
        public override int Goal => Mode.Rules.Pickups;
        public override string Details => $"health {Mode.Rules.Health}/{Mode.Rules.MaxHealth}";

        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.SubsystemRegistration)]
        private static void Register() => AutopilotDriver.Plans[typeof(ActionMode)] = () => new ActionPlan();

        public override Vector2 Step(bool lose)
        {
            if (lose) return Driver.Towards(Mode.hazards[0].transform.position);
            Vector3 here = Driver.Room.player.transform.position;
            foreach (Hazard hazard in Mode.hazards)
            {
                Vector3 away = here - hazard.transform.position;
                away.y = 0f;
                if (away.magnitude < Mode.config.hazardRadius + 0.7f) return new Vector2(away.x, away.z).normalized;
            }

            Transform target = Driver.Room.exit.transform;
            float closest = float.MaxValue;
            foreach (GameObject item in Mode.pickups)
            {
                float distance = (item.transform.position - here).sqrMagnitude;
                if (!item.activeSelf || distance >= closest) continue;
                closest = distance;
                target = item.transform;
            }

            return Driver.Towards(target.position);
        }
    }
}
