using System.IO;
using System.Linq;
using Game.Core;
using NUnit.Framework;

namespace Game.Tests
{
    /// <summary>Checks the files that people edit most: texts and layouts.</summary>
    public sealed class ContentTests
    {
        private static string[] Layouts() => Directory.GetFiles("Assets/Art", "layout.json", SearchOption.AllDirectories);
        private static string[] Languages() => Directory.GetFiles("Assets/Game/Text", "*.txt");

        [Test]
        public void EveryLanguageHasTheSameKeys()
        {
            string[] expected = TextTable.Parse(File.ReadAllText("Assets/Game/Text/es.txt")).Keys.OrderBy(key => key).ToArray();
            foreach (string file in Languages())
            {
                CollectionAssert.AreEqual(expected, TextTable.Parse(File.ReadAllText(file)).Keys.OrderBy(key => key).ToArray(), file);
            }
        }

        [TestCaseSource(nameof(Layouts))]
        public void EveryLayoutIsComplete(string file)
        {
            RoomLayout layout = RoomLayout.Parse(File.ReadAllText(file));
            Assert.AreEqual(Path.GetFileName(Path.GetDirectoryName(file)), layout.zone, "The zone has the name of its folder.");
            CollectionAssert.IsEmpty(LayoutKinds.Read().Problems(layout));
            CollectionAssert.AllItemsAreUnique(layout.objects.Select(item => item.name));
            CollectionAssert.Contains(TextTable.Parse(File.ReadAllText("Assets/Game/Text/es.txt")).Keys, "zone." + layout.zone);
        }
    }
}
