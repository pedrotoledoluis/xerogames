using System.Collections.Generic;

namespace Game.Core
{
    /// <summary>Shortest way over a grid of free and blocked cells. The bot and the layout tests use it.</summary>
    public static class GridPath
    {
        private static readonly (int x, int y)[] Steps = { (1, 0), (-1, 0), (0, 1), (0, -1) };

        /// <summary>Returns the cells from start to goal, or null when there is no way.</summary>
        public static List<(int x, int y)> Find(bool[,] blocked, (int x, int y) start, (int x, int y) goal)
        {
            if (!IsFree(blocked, start) || !IsFree(blocked, goal)) return null;
            var cameFrom = new Dictionary<(int x, int y), (int x, int y)> { [start] = start };
            var open = new Queue<(int x, int y)>();
            open.Enqueue(start);
            while (open.Count > 0)
            {
                (int x, int y) cell = open.Dequeue();
                if (cell == goal) return Trace(cameFrom, start, goal);
                foreach ((int x, int y) step in Steps)
                {
                    (int x, int y) next = (cell.x + step.x, cell.y + step.y);
                    if (!IsFree(blocked, next) || cameFrom.ContainsKey(next)) continue;
                    cameFrom[next] = cell;
                    open.Enqueue(next);
                }
            }

            return null;
        }

        private static bool IsFree(bool[,] blocked, (int x, int y) cell) =>
            cell.x >= 0 && cell.y >= 0 && cell.x < blocked.GetLength(0) && cell.y < blocked.GetLength(1) && !blocked[cell.x, cell.y];

        private static List<(int x, int y)> Trace(Dictionary<(int x, int y), (int x, int y)> cameFrom, (int x, int y) start, (int x, int y) goal)
        {
            var path = new List<(int x, int y)> { goal };
            while (path[path.Count - 1] != start) path.Add(cameFrom[path[path.Count - 1]]);
            path.Reverse();
            return path;
        }
    }
}
