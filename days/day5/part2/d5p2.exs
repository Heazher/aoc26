buttons =
  "input.txt"
  |> File.read!()
  |> String.split()
  |> Enum.map(fn token ->
    inner = token |> String.trim_leading("[") |> String.trim_trailing("]")

    cond do
      inner == "oct" ->
        :oct

      inner == "bksp" ->
        :bksp

      String.starts_with?(inner, "*") ->
        factor = inner |> String.slice(1..-1//1) |> String.to_integer()
        {:multiply, factor}

      String.starts_with?(inner, "/") ->
        divisor = inner |> String.slice(1..-1//1) |> String.to_integer()
        {:divide, divisor}

      String.contains?(inner, "->") ->
        [from, to] = String.split(inner, "->")
        {:replace, from, to}

      true ->
        {:append, inner}
    end
  end)

apply_button = fn value, button ->
  raw_result =
    case button do
      {:append, digits} ->
        text = Integer.to_string(value)
        new_text = if value == 0, do: digits, else: text <> digits
        String.to_integer(new_text)

      {:multiply, factor} ->
        value * factor

      {:divide, divisor} ->
        div(value, divisor)

      {:replace, from, to} ->
        value
        |> Integer.to_string()
        |> String.replace(from, to)
        |> String.to_integer()

      :oct ->
        value
        |> Integer.to_string(8)
        |> String.to_integer()

      :bksp ->
        div(value, 10)
    end

  # The screen only holds four digits. Too big means the press does nothing.
  if raw_result > 9999 do
    value
  else
    raw_result
  end
end

# Brute force: keep pressing every button on every newly found value until
# there is nothing new left to try.
{_frontier, reachable} =
  Enum.reduce_while(1..10_000, {MapSet.new([0]), MapSet.new([0])}, fn _round,
                                                                      {frontier, seen} ->
    next_values =
      Enum.reduce(frontier, MapSet.new(), fn value, next_seen ->
        Enum.reduce(buttons, next_seen, fn button, next_seen_again ->
          MapSet.put(next_seen_again, apply_button.(value, button))
        end)
      end)

    new_values = MapSet.difference(next_values, seen)

    if MapSet.size(new_values) == 0 do
      {:halt, {new_values, seen}}
    else
      {:cont, {new_values, MapSet.union(seen, new_values)}}
    end
  end)

answer =
  reachable
  |> Enum.sum()

IO.puts(answer)
