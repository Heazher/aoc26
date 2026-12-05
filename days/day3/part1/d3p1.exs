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

height = length(lines)
width = lines |> hd() |> String.length()

answer =
  Enum.reduce(trees, 0, fn {row, col}, total ->
    max_size = min(height - row - 1, width - col - 1)

    if max_size < 1 do
      total
    else
      squares_here =
        Enum.reduce(1..max_size, 0, fn size, count ->
          top_right = MapSet.member?(trees, {row, col + size})
          bottom_left = MapSet.member?(trees, {row + size, col})
          bottom_right = MapSet.member?(trees, {row + size, col + size})

          if top_right and bottom_left and bottom_right do
            count + 1
          else
            count
          end
        end)

      total + squares_here
    end
  end)

IO.puts(answer)
