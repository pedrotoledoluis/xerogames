using Game.Core;
using UnityEngine;

namespace Game
{
    /// <summary>Collect everything, avoid the danger and leave. RoomRules decides; this class only looks at distances.</summary>
    public sealed class ActionMode : RoomMode
    {
        public ActionConfig config;
        public GameObject[] pickups;
        public Hazard[] hazards;

        public RoomRules Rules { get; private set; }
        public override RoomOutcome Outcome => Rules.Outcome;

        public override void Begin() => Rules = new RoomRules(pickups.Length, config.health, config.safeSeconds);

        public override void Step(float seconds)
        {
            foreach (GameObject item in pickups)
            {
                if (!item.activeSelf || !room.Near(item.transform, config.pickupRadius) || !Rules.Collect()) continue;
                item.SetActive(false);
                room.Play("pickup");
                if (Rules.ExitOpen) room.exit.Open();
            }

            foreach (Hazard hazard in hazards)
            {
                hazard.Step(config.hazardSpeed, seconds);
                if (!room.Near(hazard.transform, config.hazardRadius) || !Rules.Hit(Time.time)) continue;
                room.motion.Hit();
                room.Play("hit");
            }

            if (room.Near(room.exit.transform, room.config.exitRadius)) Rules.TryLeave();
        }

        public override string Hud(GameText text) =>
            $"{text["hud.items"]} {Rules.Collected}/{Rules.Pickups}     {text["hud.health"]} {Rules.Health}/{Rules.MaxHealth}";

        public override string Hint(GameText text) => text[Rules.ExitOpen ? "hint.exit" : "hint.items"];
    }
}
