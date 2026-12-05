barcode =
  "input.txt"
  |> File.read!()
  |> String.split()
  |> Enum.join()

chars = String.to_charlist(barcode)
count = length(chars)
char_tuple = List.to_tuple(chars)

valid_period? = fn period ->
  if period == count do
    true
  else
    # Compare each position with the one a full period before it. If both
    # are known and different, this period cannot work.
    Enum.reduce_while(period..(count - 1)//1, true, fn index, _ok ->
      current = elem(char_tuple, index)
      earlier = elem(char_tuple, index - period)

      if current == ?? or earlier == ?? or current == earlier do
        {:cont, true}
      else
        {:halt, false}
      end
    end)
  end
end

answer =
  Enum.find(1..count, fn period ->
    valid_period?.(period)
  end)

IO.puts(answer)
