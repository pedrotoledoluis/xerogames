using System.Collections.Generic;
using System.Linq;

namespace Game.EditorTools
{
    public sealed class ActionModeBuilder : ModeBuilder
    {
        public override string Name => "Action";

        public override RoomMode Build(RoomController room, RoomLayout layout, IReadOnlyList<BuiltObject> objects)
        {
            var mode = room.gameObject.AddComponent<ActionMode>();
            mode.config = SceneBuilder.Config<ActionConfig>($"{layout.zone}_Action");
            mode.pickups = OfKind(objects, "pickup").Select(built => built.Body).ToArray();
            mode.hazards = OfKind(objects, "hazard").Select(built =>
            {
                var hazard = built.Body.AddComponent<Hazard>();
                hazard.from = RoomLayout.Vector(built.Item.position);
                hazard.to = RoomLayout.Vector(built.Item.patrol);
                return hazard;
            }).ToArray();
            return mode;
        }
    }
}
