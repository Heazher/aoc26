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
end

{_frontier, reachable} =
  Enum.reduce(1..3, {MapSet.new([0]), MapSet.new([0])}, fn _press, {frontier, seen} ->
    next =
      Enum.reduce(frontier, MapSet.new(), fn value, next_values ->
        Enum.reduce(buttons, next_values, fn button, next_values_again ->
          MapSet.put(next_values_again, apply_button.(value, button))
        end)
      end)

    {next, MapSet.union(seen, next)}
  end)

answer =
  reachable
  |> Enum.sum()

IO.puts(answer)
