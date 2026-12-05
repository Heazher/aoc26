colors = %{"r" => 0, "o" => 1, "y" => 2, "g" => 3, "b" => 4, "v" => 5}

program =
  "input.txt"
  |> File.read!()
  |> String.trim()
  |> String.graphemes()

{_position, distance} =
  Enum.reduce(program, {0, 0}, fn instruction, {current, total} ->
    target = Map.fetch!(colors, instruction)

    step = rem(target - current + 6, 6)
    step = if step == 0, do: 6, else: step

    {target, total + step}
  end)

IO.puts(distance)
