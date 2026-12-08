adj =
  "input.txt"
  |> File.read!()
  |> String.trim()
  |> String.split("\n", trim: true)
  |> Enum.reduce(%{}, fn line, acc ->
    [node, rest] = String.split(line, "-", parts: 2)

    rest
    |> String.split(",", trim: true)
    |> Enum.reduce(acc, fn other, acc ->
      acc
      |> Map.update(node, MapSet.new([other]), &MapSet.put(&1, other))
      |> Map.update(other, MapSet.new([node]), &MapSet.put(&1, node))
    end)
  end)

nodes = Map.keys(adj)
size = nodes |> length() |> :math.sqrt() |> round()

bfs = fn start ->
  walk = fn walk, queue, dist ->
    case :queue.out(queue) do
      {{:value, {current, d}}, queue} ->
        {queue, dist} =
          Enum.reduce(adj[current], {queue, dist}, fn next, {queue, dist} ->
            if Map.has_key?(dist, next) do
              {queue, dist}
            else
              {:queue.in({next, d + 1}, queue), Map.put(dist, next, d + 1)}
            end
          end)

        walk.(walk, queue, dist)

      {:empty, _queue} ->
        dist
    end
  end

  walk.(walk, :queue.from_list([{start, 0}]), %{start => 0})
end

corners = Enum.filter(nodes, fn node -> MapSet.size(adj[node]) == 2 end)

pairs =
  for a <- corners, b <- corners, a < b, do: {a, b}

{corner_a, corner_b} =
  Enum.find(pairs, fn {a, b} -> Map.fetch!(bfs.(a), b) == size - 1 end)

dist_a = bfs.(corner_a)
dist_b = bfs.(corner_b)
mid = div(size - 1, 2)

answer =
  Enum.find_value(nodes, fn node ->
    da = Map.fetch!(dist_a, node)
    db = Map.fetch!(dist_b, node)
    row = div(da + db - (size - 1), 2)
    col = div(da - db + (size - 1), 2)

    if row == mid and col == mid, do: node, else: nil
  end)

IO.puts(answer)
