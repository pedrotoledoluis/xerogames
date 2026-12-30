using Game.Core;
using UnityEngine;

namespace Game
{
    /// <summary>
    /// What makes one type of game different: how a room is played, won and lost. RoomController does the rest (title,
    /// pause, list of zones, sound and texts). Each type adds its own mode in its own folders and never changes this file.
    /// Keep the rules in a plain class of Scripts/Core/&lt;Type&gt; and let the mode only join them with the scene.
    /// </summary>
    public abstract class RoomMode : MonoBehaviour
    {
        /// <summary>Filled by the scene builder.</summary>
        public RoomController room;

        public abstract RoomOutcome Outcome { get; }

        /// <summary>Called once, before the first frame.</summary>
        public virtual void Begin() { }

        /// <summary>Moves the character. A type with another way to move replaces it.</summary>
        public virtual void Move(float seconds) => room.player.Step(room.Input.Move, room.config, seconds);

        /// <summary>One frame of play, after moving. It is not called while the game is paused.</summary>
        public abstract void Step(float seconds);

        /// <summary>The line at the top of the screen.</summary>
        public virtual string Hud(GameText text) => string.Empty;

        /// <summary>The line at the bottom: what to do now.</summary>
        public abstract string Hint(GameText text);
    }
}
