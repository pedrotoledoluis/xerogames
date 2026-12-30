using System.Collections;
using Game.Core;
using NUnit.Framework;
using UnityEngine;
using UnityEngine.TestTools;

namespace Game.Tests
{
    public sealed class ActionRoomTests : RoomTestBase
    {
        private ActionMode Mode => (ActionMode)Room.mode;

        [UnityTest]
        public IEnumerator EverythingCollectedOpensTheWayOut()
        {
            StopHazards();
            foreach (GameObject item in Mode.pickups) yield return Teleport(item.transform.position);
            Assert.IsTrue(Mode.Rules.ExitOpen);
            yield return Teleport(Room.exit.transform.position + Vector3.back * 0.8f);
            Assert.AreEqual(RoomOutcome.Won, Mode.Outcome);
            Assert.AreEqual(RoomPhase.Ended, Room.Phase);
        }

        [UnityTest]
        public IEnumerator TheDangerTakesHealth()
        {
            yield return Teleport(Mode.hazards[0].transform.position);
            Assert.AreEqual(Mode.Rules.MaxHealth - 1, Mode.Rules.Health);
        }

        private void StopHazards()
        {
            foreach (Hazard hazard in Mode.hazards)
            {
                hazard.transform.position = new Vector3(100f, 0f, 100f);
                hazard.from = hazard.to = hazard.transform.position;
            }
        }
    }
}
