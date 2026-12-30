using UnityEngine;
using UnityEngine.InputSystem;

namespace Game
{
    /// <summary>What the player wants to do. A person, a test and the bot all speak through it.</summary>
    public interface IGameInput
    {
        Vector2 Move { get; }
        bool ConfirmPressed { get; }
        bool DemoPressed { get; }
        bool LanguagePressed { get; }
        bool BackPressed { get; }
        /// <summary>The main action of the type of game: attack, sow, kick, dig...</summary>
        bool UsePressed { get; }
        /// <summary>The second action, when the type has one.</summary>
        bool AltPressed { get; }
        /// <summary>Index of the chosen row of a list, or -1.</summary>
        int Choice { get; }
    }

    /// <summary>Keyboard, mouse buttons and gamepad.</summary>
    public sealed class DeviceInput : IGameInput
    {
        public Vector2 Move
        {
            get
            {
                Vector2 move = Gamepad.current != null ? Gamepad.current.leftStick.ReadValue() : Vector2.zero;
                Keyboard keys = Keyboard.current;
                if (keys != null)
                {
                    if (keys.aKey.isPressed || keys.leftArrowKey.isPressed) move.x -= 1f;
                    if (keys.dKey.isPressed || keys.rightArrowKey.isPressed) move.x += 1f;
                    if (keys.sKey.isPressed || keys.downArrowKey.isPressed) move.y -= 1f;
                    if (keys.wKey.isPressed || keys.upArrowKey.isPressed) move.y += 1f;
                }

                return Vector2.ClampMagnitude(move, 1f);
            }
        }

        public bool ConfirmPressed => Pressed(Key.Enter) || Pressed(Key.Space) || (Gamepad.current?.buttonSouth.wasPressedThisFrame ?? false);
        public bool DemoPressed => Pressed(Key.Tab) || (Gamepad.current?.buttonNorth.wasPressedThisFrame ?? false);
        public bool LanguagePressed => Pressed(Key.L) || (Gamepad.current?.buttonWest.wasPressedThisFrame ?? false);
        public bool BackPressed => Pressed(Key.Escape) || (Gamepad.current?.buttonEast.wasPressedThisFrame ?? false);
        // Not the keys of Confirm: whoever presses the action in a hurry would skip the end screen.
        public bool UsePressed => Pressed(Key.E) || (Mouse.current?.leftButton.wasPressedThisFrame ?? false) || (Gamepad.current?.buttonWest.wasPressedThisFrame ?? false);
        public bool AltPressed => Pressed(Key.Q) || (Mouse.current?.rightButton.wasPressedThisFrame ?? false) || (Gamepad.current?.rightShoulder.wasPressedThisFrame ?? false);

        public int Choice
        {
            get
            {
                for (int i = 0; i < 9; i++)
                {
                    if (Pressed(Key.Digit1 + i)) return i;
                }

                return -1;
            }
        }

        private static bool Pressed(Key key) => Keyboard.current != null && Keyboard.current[key].wasPressedThisFrame;
    }
}
