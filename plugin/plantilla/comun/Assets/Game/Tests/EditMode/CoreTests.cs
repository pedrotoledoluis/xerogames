using System;
using Game.Core;
using NUnit.Framework;

namespace Game.Tests
{
    public sealed class CoreTests
    {
        [Test]
        public void APathGoesAroundAWall()
        {
            var blocked = new bool[3, 3];
            blocked[1, 0] = true;
            blocked[1, 1] = true;
            Assert.AreEqual(7, GridPath.Find(blocked, (0, 0), (2, 0)).Count);
            blocked[1, 2] = true;
            Assert.IsNull(GridPath.Find(blocked, (0, 0), (2, 0)));
        }

        [Test]
        public void TheFigureMovesAndComesBack()
        {
            var motion = new BodyMotion();
            void Run(float seconds, float walking)
            {
                for (float t = 0f; t < seconds; t += 0.02f)
                {
                    motion.Step(0.02f, walking, 0.02f, 7f, 28f, 0.3f);
                    Assert.GreaterOrEqual(motion.Height, 0f, "The feet never sink.");
                }
            }

            Run(1f, 1f);
            Assert.Greater(motion.Lean, 3f, "It leans forward when it walks.");
            motion.Hit();
            Run(0.02f, 0f);
            Assert.Less(motion.Lean, -10f, "A hit throws it back.");
            Run(2f, 0f);
            Assert.AreEqual(0f, motion.Lean, 0.05f);
            Assert.AreEqual(0f, motion.Height, 0.01f);
            motion.Win();
            Run(0.3f, 0f);
            Assert.Greater(motion.Height, 0.1f, "It jumps when it wins.");
        }

        [Test]
        public void TextsAreReadAndMistakesAreReported()
        {
            TextTable table = TextTable.Parse("; note\na = one\\ntwo\nb = x = y\n");
            Assert.AreEqual("one\ntwo", table.Get("a"));
            Assert.AreEqual("x = y", table.Get("b"));
            Assert.AreEqual("[c]", table.Get("c"));
            Assert.Throws<FormatException>(() => TextTable.Parse("a = 1\na = 2"));
            Assert.Throws<FormatException>(() => TextTable.Parse("no equals sign"));
        }
    }
}
