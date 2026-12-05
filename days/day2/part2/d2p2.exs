colors = %{"r" => 0, "o" => 1, "y" => 2, "g" => 3, "b" => 4, "v" => 5}

program =
  "input.txt"
  |> File.read!()
  |> String.trim()
  |> String.graphemes()

counts = Enum.frequencies(program)
instruction_count = length(program)

{_position, _remaining, distance} =
  Enum.reduce(1..instruction_count, {0, counts, 0}, fn _step, {current, remaining, total} ->
    {best_color, best_distance} =
      Enum.reduce(colors, {nil, -1}, fn {color, target}, {best_color, best_distance} ->
        if Map.get(remaining, color, 0) > 0 do
          step = rem(target - current + 6, 6)
          step = if step == 0, do: 6, else: step

          if step > best_distance do
            {color, step}
          else
            {best_color, best_distance}
          end
        else
          {best_color, best_distance}
        end
      end)

    target = Map.fetch!(colors, best_color)
    remaining = Map.update!(remaining, best_color, fn count -> count - 1 end)

    {target, remaining, total + best_distance}
  end)

IO.puts(distance)
