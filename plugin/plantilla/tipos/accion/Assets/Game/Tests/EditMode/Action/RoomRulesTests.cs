using Game.Core;
using NUnit.Framework;

namespace Game.Tests
{
    public sealed class RoomRulesTests
    {
        [Test]
        public void TheExitOpensWithTheLastItem()
        {
            var rules = new RoomRules(2, 3, 1f);
            Assert.IsTrue(rules.Collect());
            Assert.IsFalse(rules.TryLeave());
            Assert.IsTrue(rules.Collect());
            Assert.IsFalse(rules.Collect(), "There is nothing left to collect.");
            Assert.IsTrue(rules.TryLeave());
            Assert.AreEqual(RoomOutcome.Won, rules.Outcome);
        }

        [Test]
        public void AHitGivesAMomentWithoutDamage()
        {
            var rules = new RoomRules(1, 2, 1.5f);
            Assert.IsTrue(rules.Hit(10f));
            Assert.IsFalse(rules.Hit(11f));
            Assert.AreEqual(1, rules.Health);
            Assert.IsTrue(rules.Hit(11.6f));
            Assert.AreEqual(RoomOutcome.Lost, rules.Outcome);
        }

        [Test]
        public void NothingChangesAfterTheEnd()
        {
            var rules = new RoomRules(0, 1, 0f);
            Assert.IsTrue(rules.TryLeave());
            Assert.IsFalse(rules.Hit(5f));
            Assert.AreEqual(1, rules.Health);
        }
    }
}
