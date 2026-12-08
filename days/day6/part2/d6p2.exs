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

coords =
  Enum.into(nodes, %{}, fn node ->
    da = Map.fetch!(dist_a, node)
    db = Map.fetch!(dist_b, node)
    row = div(da + db - (size - 1), 2)
    col = div(da - db + (size - 1), 2)
    {node, {row, col}}
  end)

targets = %{"1" => {47, 30}, "2" => {29, 59}, "3" => {56, 35}}

mats = [
  {{1, 0}, {0, 1}},
  {{0, -1}, {1, 0}},
  {{-1, 0}, {0, -1}},
  {{0, 1}, {-1, 0}},
  {{1, 0}, {0, -1}},
  {{-1, 0}, {0, 1}},
  {{0, 1}, {1, 0}},
  {{0, -1}, {-1, 0}}
]

apply = fn {{a, b}, {d, e}}, {row, col} -> {a * row + b * col, d * row + e * col} end

answer =
  Enum.find_value(mats, fn mat ->
    {p1_row, p1_col} = coords["1"]
    {q1x, q1y} = apply.(mat, {p1_row, p1_col})
    {t1x, t1y} = targets["1"]
    tx = t1x - q1x
    ty = t1y - q1y

    ok =
      Enum.all?(targets, fn {id, {txe, tye}} ->
        {row, col} = coords[id]
        {x, y} = apply.(mat, {row, col})
        {x + tx, y + ty} == {txe, tye}
      end)

    if ok do
      {row, col} = coords["2026"]
      {x, y} = apply.(mat, {row, col})
      {x + tx, y + ty}
    else
      nil
    end
  end)

{x, y} = answer
IO.puts("#{x},#{y}")
