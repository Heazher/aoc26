ids =
  "input.txt"
  |> File.read!()
  |> String.split()
  |> Enum.map(&String.to_integer/1)

answer =
  ids
  |> Enum.frequencies()
  |> Enum.sort_by(fn {_id, count} -> -count end)
  |> Enum.take(3)
  |> Enum.map(fn {id, _count} -> id end)
  |> Enum.product()

IO.puts(answer)
