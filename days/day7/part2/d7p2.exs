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

names =
  instructions
  |> Enum.flat_map(fn
    {:at, name, _} -> [name]
    {:from, name, _, from} -> [name, from]
    {:between, name, a, b} -> [name, a, b]
  end)
  |> Enum.uniq()

index = names |> Enum.with_index() |> Map.new()

add = fn coeffs, i, value ->
  next = Map.get(coeffs, i, 0.0) + value
  if abs(next) < 1.0e-12, do: Map.delete(coeffs, i), else: Map.put(coeffs, i, next)
end

rows =
  Enum.map(instructions, fn
    {:at, name, {x, y}} ->
      %{coeffs: %{index[name] => 1.0}, x: x * 1.0, y: y * 1.0}

    {:from, name, {dx, dy}, from} ->
      coeffs = %{} |> add.(index[name], 1.0) |> add.(index[from], -1.0)
      %{coeffs: coeffs, x: dx * 1.0, y: dy * 1.0}

    {:between, name, a, b} ->
      coeffs = %{} |> add.(index[name], 2.0) |> add.(index[a], -1.0) |> add.(index[b], -1.0)
      %{coeffs: coeffs, x: 0.0, y: 0.0}
  end)

{pivots, _rows} =
  Enum.reduce(0..(length(names) - 1), {%{}, rows}, fn col, {pivots, remaining} ->
    {pivot, rest} =
      case Enum.split_with(remaining, fn row -> abs(Map.get(row.coeffs, col, 0.0)) > 1.0e-9 end) do
        {[], rest} -> {nil, rest}
        {[pivot | others], rest} -> {pivot, others ++ rest}
      end

    if pivot == nil do
      {pivots, remaining}
    else
      pivot_value = pivot.coeffs[col]

      pivot = %{
        pivot
        | coeffs: Map.new(pivot.coeffs, fn {j, value} -> {j, value / pivot_value} end),
          x: pivot.x / pivot_value,
          y: pivot.y / pivot_value
      }

      rest =
        Enum.map(rest, fn row ->
          factor = Map.get(row.coeffs, col, 0.0)

          if abs(factor) < 1.0e-9 do
            row
          else
            coeffs =
              Enum.reduce(pivot.coeffs, row.coeffs, fn {j, value}, acc ->
                add.(acc, j, -factor * value)
              end)

            %{row | coeffs: coeffs, x: row.x - factor * pivot.x, y: row.y - factor * pivot.y}
          end
        end)

      {Map.put(pivots, col, pivot), rest}
    end
  end)

solution =
  pivots
  |> Enum.sort_by(fn {col, _row} -> -col end)
  |> Enum.reduce(%{}, fn {col, row}, sol ->
    sum_x =
      Enum.reduce(row.coeffs, 0.0, fn {j, value}, acc ->
        if j == col, do: acc, else: acc + value * Map.get(sol, j, 0.0)
      end)

    sum_y =
      Enum.reduce(row.coeffs, 0.0, fn {j, value}, acc ->
        if j == col, do: acc, else: acc + value * Map.get(sol, {j, :y}, 0.0)
      end)

    sol
    |> Map.put(col, row.x - sum_x)
    |> Map.put({col, :y}, row.y - sum_y)
  end)

x_index = index["X"]
x = solution[x_index] |> round()
y = solution[{x_index, :y}] |> round()

IO.puts("#{x},#{y}")
