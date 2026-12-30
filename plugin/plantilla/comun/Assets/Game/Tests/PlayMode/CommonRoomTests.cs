using System.Collections;
using Game.Core;
using NUnit.Framework;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.TestTools;

namespace Game.Tests
{
    /// <summary>What every type of game has to keep.</summary>
    public sealed class CommonRoomTests : RoomTestBase
    {
        [UnityTest]
        public IEnumerator ThePlayerWalks()
        {
            Vector3 before = Room.player.transform.position;
            Input.Move = Vector2.up;
            yield return new WaitForSeconds(0.5f);
            Assert.Greater(Room.player.transform.position.z, before.z + 0.5f);
            Assert.AreEqual(0f, Room.player.transform.position.y, 0.02f, "The feet touch the floor.");
        }

        [UnityTest]
        public IEnumerator ThePauseStopsTheRoom()
        {
            Input.PressBack();
            yield return null;
            yield return null;
            Assert.AreEqual(RoomPhase.Paused, Room.Phase);
            Vector3 before = Room.player.transform.position;
            Input.Move = Vector2.up;
            yield return new WaitForSeconds(0.2f);
            Assert.AreEqual(before.z, Room.player.transform.position.z, 0.001f);
        }

        [UnityTest]
        public IEnumerator TheTitleAsksBeforeClosingTheGame()
        {
            yield return SceneManager.LoadSceneAsync("Room01");
            var title = Object.FindAnyObjectByType<RoomController>();
            title.Input = Input;
            foreach (RoomPhase expected in new[] { RoomPhase.Leaving, RoomPhase.Title })
            {
                Input.PressBack();
                yield return null;
                yield return null;
                Assert.AreEqual(expected, title.Phase);
            }
        }

        [UnityTest]
        public IEnumerator InTheCommonBaseTheExitWins()
        {
            // A type with its own mode tests its own way to win. Until that mode exists, its room may have no exit.
            if (!(Room.mode is WalkMode) || Room.exit == null) yield break;
            yield return Teleport(Room.exit.transform.position + Vector3.back * 0.8f);
            Assert.AreEqual(RoomOutcome.Won, Room.mode.Outcome);
            Assert.AreEqual(RoomPhase.Ended, Room.Phase);
        }
    }
}
