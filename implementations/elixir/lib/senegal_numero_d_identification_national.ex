defmodule PublicProjects.SenegalNumeroDIdentificationNational do
  @moduledoc ~S"""
  Validates the National Identification Number (NIN) of Senegal (Numéro d'identification national
  (NIN)).

  Thirteen digits under Decree 2005-787: a sex digit (1 male, 2 female), the three-digit civil
  registry centre, the four-digit year the birth was registered and a five-digit registration
  number, sometimes followed by a one-digit differentiation index. There is no check digit.

  Thirteen digits (Decree 2005-787), the national identification number (NIN): a sex digit (1
  male, 2 female), the three-digit civil registry centre, the four-digit year the birth was
  registered and a five-digit registration number, sometimes followed by a one-digit
  differentiation index. There is no check digit.

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:length`: too few or too many characters once separators are removed.
  * `:structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block,
    a region code that does not exist, or a serial that is never issued.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.SenegalNumeroDIdentificationNational.validate("1 234 1985 01234")
      :ok
      iex> PublicProjects.SenegalNumeroDIdentificationNational.validate("§ 234 1985 01234")
      {:error, :characters}
      iex> PublicProjects.SenegalNumeroDIdentificationNational.compact("1 234 1985 01234")
      "1234198501234"

  This module is the Elixir twin of the Rust crate `senegal-numero-d-identification-national`:
  same rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A National Identification Number (NIN) (Senegal) that has passed `validate/1`, held in its
  compact form. Make one with `parse/1` or `parse!/1`; two spellings of one identifier give equal
  structs.
  """
  @type t :: %__MODULE__{value: String.t()}

  @typedoc """
  Why an identifier failed validation: which rule it broke. The kinds are the same in every
  identifier package of this family, and match the Rust crates' `Error` variants:

  * `:characters`: Characters that cannot appear in this identifier. For this identifier: a
    character outside the identifier's alphabet, such as a letter where only digits belong, a
    lower-case letter, or a symbol.
  * `:length`: The wrong number of characters. For this identifier: too few or too many characters
    once separators are removed.
  * `:checksum`: The check digit or check letter does not match. Never reported by this
    identifier; it exists so that every identifier package has the same error kinds.
  * `:date`: An embedded date of birth that is not a real calendar date. Never reported by this
    identifier; it exists so that every identifier package has the same error kinds.
  * `:structure`: Another structural rule of the scheme (an unassigned prefix, a reserved block,
    an impossible serial). For this identifier: a rule of the scheme is broken, such as an
    unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
    never issued.
  """
  @type kind :: :characters | :length | :checksum | :date | :structure

  defmodule Error do
    @moduledoc """
    Raised by `PublicProjects.SenegalNumeroDIdentificationNational.parse!/1` when a value fails
    validation. The `:kind` field is the rule broken; the message is
    `PublicProjects.SenegalNumeroDIdentificationNational.describe(kind)` and never contains any
    part of the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.SenegalNumeroDIdentificationNational.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.SenegalNumeroDIdentificationNational.describe(kind)
  end

  @doc ~S"""
  Validates a National Identification Number (NIN) (Senegal). The value is first reduced to its
  compact form; the rules then run in order and the first one broken is returned as `{:error,
  kind}`. Returns `:ok` when every rule passes. A passing value is well formed; it is not proof
  that the identifier was issued.

  ## Examples

      iex> PublicProjects.SenegalNumeroDIdentificationNational.validate("1 234 1985 01234")
      :ok
      iex> PublicProjects.SenegalNumeroDIdentificationNational.validate("§ 234 1985 01234")
      {:error, :characters}
  """
  @spec validate(String.t()) :: :ok | {:error, kind()}
  def validate(value) when is_binary(value) do
    # Separators are removed first, then the identifier's own rules run on what remains.
    validate_compact(compact_unchecked(value))
  end

  @doc ~S"""
  Returns `true` when `validate/1` accepts the identifier.

  ## Examples

      iex> PublicProjects.SenegalNumeroDIdentificationNational.valid?("1 234 1985 01234")
      true
      iex> PublicProjects.SenegalNumeroDIdentificationNational.valid?("")
      false
  """
  @spec valid?(String.t()) :: boolean()
  def valid?(value) when is_binary(value), do: validate(value) == :ok

  @doc ~S"""
  Returns the form that is validated and stored. The identifier with its separators (space, dot,
  dash, slash) removed; nothing else is touched. It never fails: validation, not normalization,
  decides whether a value is acceptable. Applying it twice gives the same result as applying it
  once.

  ## Examples

      iex> PublicProjects.SenegalNumeroDIdentificationNational.compact("1 234 1985 01234")
      "1234198501234"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.SenegalNumeroDIdentificationNational.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.SenegalNumeroDIdentificationNational` struct.

  ## Examples

      iex> PublicProjects.SenegalNumeroDIdentificationNational.parse("1 234 1985 01234")
      {:ok, %PublicProjects.SenegalNumeroDIdentificationNational{value: "1234198501234"}}
      iex> PublicProjects.SenegalNumeroDIdentificationNational.parse("§ 234 1985 01234")
      {:error, :characters}
  """
  @spec parse(String.t()) :: {:ok, t()} | {:error, kind()}
  def parse(value) when is_binary(value) do
    case validate(value) do
      :ok -> {:ok, %__MODULE__{value: compact_unchecked(value)}}
      {:error, kind} -> {:error, kind}
    end
  end

  @doc ~S"""
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.SenegalNumeroDIdentificationNational.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.SenegalNumeroDIdentificationNational.parse!("1 234 1985 01234"))
      "1234198501234"
      iex> PublicProjects.SenegalNumeroDIdentificationNational.parse!("§ 234 1985 01234")
      ** (PublicProjects.SenegalNumeroDIdentificationNational.Error) characters that cannot appear in this identifier
  """
  @spec parse!(String.t()) :: t()
  def parse!(value) when is_binary(value) do
    case parse(value) do
      {:ok, id} -> id
      {:error, kind} -> raise Error, kind: kind
    end
  end

  defimpl String.Chars do
    def to_string(%{value: value}), do: value
  end

  # -------------------------------------------------------------------------------------------
  # The validator. It receives the compact form and applies the scheme's rules in order,
  # returning the first rule broken as {:error, kind}, or :ok when every rule passes. It
  # returns exactly what the Rust crate's validator returns for the same input.

  defp validate_compact(s) do
    # Thirteen digits, or fourteen with the differentiation index.
    with :ok <- check_digits(s, [13, 14]) do
      # The first digit is the sex: 1 male, 2 female; anything else is Structure.
      if :binary.at(s, 0) in [?1, ?2], do: :ok, else: {:error, :structure}
    end
  end

  # Removes separators; see compact/1.
  defp compact_unchecked(value) do
    strip_separators(value)
  end

  # -------------------------------------------------------------------------------------------
  # Private helpers. Each identifier package carries its own copy of the helpers it uses, so
  # the packages share no code and have no dependencies.

  # The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
  # The separators are ASCII, so working on bytes leaves every multi-byte character intact.
  defp strip_separators(value) do
    for <<b <- value>>, b not in [?\s, ?., ?-, ?/], into: "", do: <<b>>
  end

  # True when `s` is non-empty and every byte is an ASCII digit.
  defp is_digits(s) do
    s != "" and Enum.all?(:binary.bin_to_list(s), &(&1 in ?0..?9))
  end

  # Every byte a digit (else :characters), and one of the allowed lengths (else :length).
  defp check_digits(s, lengths) do
    cond do
      not is_digits(s) -> {:error, :characters}
      byte_size(s) not in lengths -> {:error, :length}
      true -> :ok
    end
  end
end
