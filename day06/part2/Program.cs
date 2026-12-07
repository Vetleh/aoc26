string line;
var nodes = new Dictionary<int, int[]>();

static int FindLengthTo2026(Dictionary<int, int[]> nodes, int numberToCheck, int target = 2026)
{
    if (numberToCheck == target)
        return 0;

    var staleNodes = new HashSet<int>();
    var running = true;
    var queue = new Queue<int>();
    var counter = 0;
    queue.Enqueue(numberToCheck);
    while (running)
    {
        int[] lookedAtNodes = [];
        counter++;
        while (queue.Count() > 0)
        {
            int node = queue.Dequeue();
            staleNodes.Add(node);
            int[] vals = nodes[node];
            lookedAtNodes = [.. lookedAtNodes.Concat(vals).Where(n => !staleNodes.Contains(n))];
        }
        if (lookedAtNodes.Contains(target))
        {
            running = false;
        }
        else
        {
            foreach (int number in lookedAtNodes.Distinct())
            {
                queue.Enqueue(number);
            }
        }
    }
    return counter;
}
try
{
    StreamReader sr = new("./day06/input.txt");
    line = sr.ReadLine()!;
    while (line != null)
    {
        var mainNode = int.Parse(line.Split("-")[0]);
        var sinks = Array.ConvertAll(line.Split('-', ',')[1..], int.Parse).ToArray();
        if (!nodes.ContainsKey(mainNode))
        {
            nodes[mainNode] = sinks;
        }
        else
        {
            nodes[mainNode] = [.. nodes[mainNode].Union(sinks)];
        }
        foreach (int sink in sinks)
        {
            if (!nodes.ContainsKey(sink))
            {
                nodes[sink] = [mainNode];
            }
            else
            {
                nodes[sink] = [.. nodes[sink].Append(mainNode)];
            }
        }
        line = sr.ReadLine()!;
    }
    (int Id, int X, int Y)[] anchors = [(1, 47, 30), (2, 29, 59), (3, 56, 35)];
    var corners = nodes.Where(entry => entry.Value.Length == 2).Select(entry => entry.Key);

    // Find the right corner (bottom for 1 and top for -1)
    // then subtracts the distance from the corner x + y or x - y
    // https://cp-algorithms.com/geometry/manhattan-distance.html#rotating-the-points-and-chebyshev-distance
    int FindProjection(int ySign)
    {
        // The right corner gives the same projection + distance for every anchor.
        var corner = corners
            .Select(id =>
                (
                    Id: id,
                    Offsets: anchors
                        .Select(a => a.X + ySign * a.Y + FindLengthTo2026(nodes, a.Id, id))
                        .Distinct()
                        .ToArray()
                )
            )
            .Single(c => c.Offsets.Length == 1);

        return corner.Offsets[0] - FindLengthTo2026(nodes, corner.Id);
    }
    // Find sum of 2026 coordinates
    int sum = FindProjection(1);
    // Find diff of 2026 coordinates
    int difference = FindProjection(-1);
    // sum + diff -> (x + y) + (x - y) so divide by 2 to find x
    int x = (sum + difference) / 2;
    // sum is x + y, so subtract x to find y
    int y = sum - x;
    Console.WriteLine($"{x},{y}");

    sr.Close();
}
catch (Exception e)
{
    Console.WriteLine("Exception: " + e.Message);
}
return 0;
