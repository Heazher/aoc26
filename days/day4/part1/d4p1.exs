valid_period? = fn chars, period ->
  result =
    Enum.reduce_while(Enum.with_index(chars), %{}, fn {char, index}, seen ->
      if char == "?" do
        {:cont, seen}
      else
        slot = rem(index, period)

        case Map.fetch(seen, slot) do
          :error ->
            {:cont, Map.put(seen, slot, char)}

          {:ok, ^char} ->
            {:cont, seen}

          {:ok, _other} ->
            {:halt, :conflict}
        end
      end
    end)

  result != :conflict
end

lines =
  "input.txt"
  |> File.read!()
  |> String.split("\n", trim: true)

answer =
  lines
  |> Enum.map(fn line ->
    chars = String.graphemes(line)
    Enum.find(1..length(chars), fn period ->
      valid_period?.(chars, period)
    end)
  end)
  |> Enum.sum()

IO.puts(answer)
