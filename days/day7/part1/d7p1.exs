parse_coord = fn text ->
  [x, y] = String.split(text, ",", parts: 2)
  {String.to_integer(x), String.to_integer(y)}
end

instructions =
  "input.txt"
  |> File.read!()
  |> String.trim()
  |> String.split("\n", trim: true)
  |> Enum.map(fn line ->
    cond do
      Regex.match?(~r/^([A-Z0-9]+) is at (-?\d+,-?\d+)$/, line) ->
        [_, name, coord] = Regex.run(~r/^([A-Z0-9]+) is at (-?\d+,-?\d+)$/, line)
        {:at, name, parse_coord.(coord)}

      Regex.match?(~r/^([A-Z0-9]+) is ([+\-]?\d+,[+\-]?\d+) from ([A-Z0-9]+)$/, line) ->
        [_, name, delta, from] =
          Regex.run(~r/^([A-Z0-9]+) is ([+\-]?\d+,[+\-]?\d+) from ([A-Z0-9]+)$/, line)

        {:from, name, parse_coord.(delta), from}

      Regex.match?(~r/^([A-Z0-9]+) is between ([A-Z0-9]+) and ([A-Z0-9]+)$/, line) ->
        [_, name, a, b] =
          Regex.run(~r/^([A-Z0-9]+) is between ([A-Z0-9]+) and ([A-Z0-9]+)$/, line)

        {:between, name, a, b}
    end
  end)

put_known = fn known, name, coord, changed ->
  case Map.fetch(known, name) do
    :error -> {Map.put(known, name, coord), true}
    {:ok, ^coord} -> {known, changed}
    {:ok, other} -> raise "conflict for #{name}: #{inspect(other)} vs #{inspect(coord)}"
  end
end

solve = fn solve, known ->
  {known, changed} =
    Enum.reduce(instructions, {known, false}, fn instruction, {known, changed} ->
      case instruction do
        {:at, name, coord} ->
          put_known.(known, name, coord, changed)

        {:from, name, {dx, dy}, from} ->
          has_name = Map.has_key?(known, name)
          has_from = Map.has_key?(known, from)

          cond do
            has_name and has_from ->
              {known, changed}

            has_from ->
              {x, y} = known[from]
              put_known.(known, name, {x + dx, y + dy}, changed)

            has_name ->
              {x, y} = known[name]
              put_known.(known, from, {x - dx, y - dy}, changed)

            true ->
              {known, changed}
          end

        {:between, name, a, b} ->
          has_name = Map.has_key?(known, name)
          has_a = Map.has_key?(known, a)
          has_b = Map.has_key?(known, b)

          cond do
            has_name and has_a and has_b ->
              {known, changed}

            has_a and has_b ->
              {ax, ay} = known[a]
              {bx, by} = known[b]
              put_known.(known, name, {div(ax + bx, 2), div(ay + by, 2)}, changed)

            has_name and has_a ->
              {nx, ny} = known[name]
              {ax, ay} = known[a]
              put_known.(known, b, {2 * nx - ax, 2 * ny - ay}, changed)

            has_name and has_b ->
              {nx, ny} = known[name]
              {bx, by} = known[b]
              put_known.(known, a, {2 * nx - bx, 2 * ny - by}, changed)

            true ->
              {known, changed}
          end
      end
    end)

  if changed, do: solve.(solve, known), else: known
end

known =
  instructions
  |> Enum.reduce(%{}, fn
    {:at, name, coord}, acc -> Map.put(acc, name, coord)
    _, acc -> acc
  end)
  |> then(fn known -> solve.(solve, known) end)

{x, y} = Map.fetch!(known, "SHOVEL")
IO.puts("#{x},#{y}")
