string line;
var nodes = new Dictionary<int, int[]>();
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

    int[] corners = new int[4];
    int count = 0;
    foreach (var entry in nodes)
    {
        if (entry.Value.Length == 2)
        {
            corners[count++] = entry.Key;
        }
    }

    var staleNodes = new HashSet<int>();
    var running = true;
    var queue = new Queue<int>();
    foreach (int corner in corners)
    {
        queue.Enqueue(corner);
    }
    while (running)
    {
        int[] lookedAtNodes = [];
        while (queue.Count() > 0)
        {
            int node = queue.Dequeue();
            staleNodes.Add(node);
            int[] vals = nodes[node];
            lookedAtNodes = [.. lookedAtNodes.Concat(vals).Where(n => !staleNodes.Contains(n))];
        }
        var match = lookedAtNodes
            .GroupBy(number => number)
            .FirstOrDefault(group => group.Count() == 4);

        if (match is not null)
        {
            int number = match.Key;
            running = false;
            Console.WriteLine(number);
        }
        else
        {
            foreach (int number in lookedAtNodes.Distinct())
            {
                queue.Enqueue(number);
            }
        }
    }

    sr.Close();
}
catch (Exception e)
{
    Console.WriteLine("Exception: " + e.Message);
}
return 0;
