using Game.Core;

namespace Game
{
    /// <summary>The mode of a game whose type has no playable base yet: walk to the exit. Nothing can be lost.</summary>
    public sealed class WalkMode : RoomMode
    {
        private RoomOutcome _outcome;

        public override RoomOutcome Outcome => _outcome;

        public override void Step(float seconds)
        {
            if (room.exit != null && room.Near(room.exit.transform, room.config.exitRadius)) _outcome = RoomOutcome.Won;
        }

        public override string Hint(GameText text) => text["hint.walk"];
    }
}
