# ==== senegal-numero-d-identification-national
def validate_compact(s)
  # Thirteen digits, or fourteen with the differentiation index.
  shape = check_digits(s, 13, 14)
  return shape if shape

  # The first digit is the sex: 1 male, 2 female; anything else is Structure.
  %w[1 2].include?(s[0]) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "123419850123", :length
  assert_kind "3234198501234", :structure
  assert_kind "22341985012341", nil
end
