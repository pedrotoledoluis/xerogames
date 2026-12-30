using UnityEngine;

namespace Game.Autopilot
{
    /// <summary>
    /// How the bot plays one type of game. AutopilotDriver does the rest: it walks around objects, takes the pictures and
    /// writes the report. A type adds its plan in Autopilot/&lt;Type&gt; and registers it before the scene loads:
    /// [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.SubsystemRegistration)]
    /// private static void Register() => AutopilotDriver.Plans[typeof(MyMode)] = () => new MyPlan();
    /// </summary>
    public abstract class BotPlan
    {
        public AutopilotDriver Driver { get; set; }

        /// <summary>False while the game has no way to lose. Then -autopilot lose is reported as a failure.</summary>
        public virtual bool CanLose => true;
        /// <summary>How much of the goal is done. A picture is taken each time it grows.</summary>
        public virtual int Progress => 0;
        public virtual int Goal => 0;
        /// <summary>Other numbers for the report, such as the health that is left.</summary>
        public virtual string Details => string.Empty;
        /// <summary>Seconds of play before the bot gives up. A type with long rounds raises it.</summary>
        public virtual float TimeLimit => 120f;
        /// <summary>Set them in each Step. The game sees a press during one frame, also while a picture is taken.</summary>
        public bool UsePressed { get; protected set; }
        public bool AltPressed { get; protected set; }

        /// <summary>Called each frame. Returns where to walk; Driver.Towards finds the way.</summary>
        public abstract Vector2 Step(bool lose);
    }

    /// <summary>For the common base: walks to the exit.</summary>
    public sealed class WalkPlan : BotPlan
    {
        public override bool CanLose => false;

        public override Vector2 Step(bool lose) => Driver.Room.exit != null ? Driver.Towards(Driver.Room.exit.transform.position) : Vector2.zero;
    }
}
