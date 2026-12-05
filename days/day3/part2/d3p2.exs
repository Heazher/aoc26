lines =
  "input.txt"
  |> File.read!()
  |> String.split("\n", trim: true)

trees =
  lines
  |> Enum.with_index()
  |> Enum.reduce(MapSet.new(), fn {line, row}, acc ->
    line
    |> String.graphemes()
    |> Enum.with_index()
    |> Enum.reduce(acc, fn {char, col}, acc ->
      if char == "#" do
        MapSet.put(acc, {row, col})
      else
        acc
      end
    end)
  end)

points = MapSet.to_list(trees)

pairs =
  for {p1, i} <- Enum.with_index(points),
      {p2, j} <- Enum.with_index(points),
      i < j do
    {p1, p2}
  end

corner_hits =
  Enum.reduce(pairs, 0, fn {{r1, c1}, {r2, c2}}, total ->
    dr = r2 - r1
    dc = c2 - c1

    row_step_1 = -dc
    col_step_1 = dr
    p3_1 = {r1 + row_step_1, c1 + col_step_1}
    p4_1 = {r2 + row_step_1, c2 + col_step_1}

    row_step_2 = dc
    col_step_2 = -dr
    p3_2 = {r1 + row_step_2, c1 + col_step_2}
    p4_2 = {r2 + row_step_2, c2 + col_step_2}

    found = 0

    found =
      if MapSet.member?(trees, p3_1) and MapSet.member?(trees, p4_1) do
        found + 1
      else
        found
      end

    found =
      if MapSet.member?(trees, p3_2) and MapSet.member?(trees, p4_2) do
        found + 1
      else
        found
      end

    total + found
  end)

answer = div(corner_hits, 4)

IO.puts(answer)
