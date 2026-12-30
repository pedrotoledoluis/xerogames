using System.Collections;
using NUnit.Framework;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.TestTools;

namespace Game.Tests
{
    /// <summary>Opens the generated scene and plays it with scripted input. Run the scene action first.</summary>
    public abstract class RoomTestBase
    {
        protected RoomController Room { get; private set; }
        protected ScriptedInput Input { get; private set; }

        [UnitySetUp]
        public IEnumerator Open()
        {
            yield return SceneManager.LoadSceneAsync("Room01");
            Room = Object.FindAnyObjectByType<RoomController>();
            Assert.IsNotNull(Room, "Room01 is not generated yet.");
            Input = new ScriptedInput();
            Room.Input = Input;
            Input.ConfirmPressed = true;
            yield return null;
            yield return null;
            Input.ConfirmPressed = false;
            Assert.AreEqual(RoomPhase.Playing, Room.Phase);
        }

        /// <summary>A CharacterController ignores a new position while it is enabled.</summary>
        protected IEnumerator Teleport(Vector3 position)
        {
            var body = Room.player.GetComponent<CharacterController>();
            body.enabled = false;
            Room.player.transform.position = new Vector3(position.x, 0.05f, position.z);
            body.enabled = true;
            yield return null;
            yield return null;
        }

        /// <summary>
        /// Back, use and alt are pressed during the next frame only. A test that waits can go on some frames later, and a
        /// button that stays down would act again in each of them.
        /// </summary>
        protected sealed class ScriptedInput : IGameInput
        {
            private int _backFrame = -1;
            private int _useFrame = -1;
            private int _altFrame = -1;

            public Vector2 Move { get; set; }
            public bool ConfirmPressed { get; set; }
            public bool DemoPressed => false;
            public bool LanguagePressed => false;
            public bool BackPressed => Time.frameCount == _backFrame;
            public bool UsePressed => Time.frameCount == _useFrame;
            public bool AltPressed => Time.frameCount == _altFrame;
            public int Choice => -1;

            public void PressBack() => _backFrame = Time.frameCount + 1;
            public void PressUse() => _useFrame = Time.frameCount + 1;
            public void PressAlt() => _altFrame = Time.frameCount + 1;
        }
    }
}
