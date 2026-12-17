# ==== senegal-numero-d-identification-national
defp validate_compact(s) do
  # Thirteen digits, or fourteen with the differentiation index.
  with :ok <- check_digits(s, [13, 14]) do
    # The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if :binary.at(s, 0) in [?1, ?2], do: :ok, else: {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("123419850123", :length)
  expect("3234198501234", :structure)
  expect("22341985012341", :ok)
end
