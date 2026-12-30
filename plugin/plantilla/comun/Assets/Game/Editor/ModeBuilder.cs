using System.Collections.Generic;
using System.Linq;
using UnityEngine;

namespace Game.EditorTools
{
    /// <summary>An object of the layout together with what was built for it.</summary>
    public sealed class BuiltObject
    {
        public LayoutObject Item;
        public GameObject Body;
    }

    /// <summary>
    /// Puts the mode of one type of game in a generated scene. SceneBuilder finds the class by itself: a type only has to
    /// add one that derives from this, in Editor/&lt;Type&gt;.
    /// </summary>
    public abstract class ModeBuilder
    {
        /// <summary>What "mode" says in layout.json when a game mixes types.</summary>
        public abstract string Name { get; }

        /// <summary>Adds the mode to the room and gives it its objects. Room, player and exit are ready.</summary>
        public abstract RoomMode Build(RoomController room, RoomLayout layout, IReadOnlyList<BuiltObject> objects);

        protected static BuiltObject[] OfKind(IEnumerable<BuiltObject> objects, string kind) => objects.Where(built => built.Item.kind == kind).ToArray();
    }
}
