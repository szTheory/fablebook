defmodule Fablebook.Canon.Contrast do
  @moduledoc false

  alias Fablebook.Error

  @minimums %{
    "body" => 4.5,
    "descriptor" => 4.5,
    "caption" => 4.5,
    "application-copy" => 4.5,
    "hero" => 3.0,
    "link" => 4.5,
    "focus" => 3.0,
    "artwork" => 3.0
  }

  @tolerance 0.05
  @schemes ["dark", "light"]

  @spec relative_luminance(term()) :: float()
  def relative_luminance(%{components: [red, green, blue]}), do: luminance(red, green, blue)

  def relative_luminance("#" <> _ = hex) do
    case hex_components(hex) do
      {:ok, [red, green, blue]} -> luminance(red, green, blue)
      :error -> raise ArgumentError, "expected a #RRGGBB hex color"
    end
  end

  @spec ratio(term(), term()) :: float()
  def ratio(foreground, background) do
    {darkest, brightest} =
      Enum.min_max([relative_luminance(foreground), relative_luminance(background)])

    (brightest + 0.05) / (darkest + 0.05)
  end

  @spec check(map()) :: {:ok, map()} | {:error, Error.t()}
  def check(%{tokens: tokens, raw: raw}) do
    with {:ok, pairs} <- pairs(raw),
         {:ok, report} <- build_report(pairs, tokens) do
      case failures(report) do
        [] ->
          {:ok, report}

        failed ->
          {:error,
           invalid("Contrast pair does not meet its declared value", %{
             report: report,
             failures: failed,
             fix: "Recompute the pair and update the token colors or the declared ratio"
           })}
      end
    end
  end

  def check(_loaded) do
    {:error,
     invalid("Contrast check expects the loaded token set", %{
       fix: "Pass the result of Fablebook.Canon.Tokens.load/2"
     })}
  end

  defp pairs(raw) do
    case get_in(raw, ["color", "contrast-pairs"]) do
      nil ->
        {:error,
         invalid("Token set declares no contrast pairs", %{
           fix: "Declare color.contrast-pairs.<pair>.<scheme>"
         })}

      pairs when is_map(pairs) ->
        {:ok, pairs}

      _ ->
        {:error,
         invalid("Contrast pairs must be a JSON object", %{
           fix: "Declare color.contrast-pairs.<pair>.<scheme>"
         })}
    end
  end

  defp build_report(pairs, tokens) do
    case check_pair_keys(pairs) do
      :ok -> build_pairs(pairs, tokens)
      {:error, error} -> {:error, error}
    end
  end

  defp build_pairs(pairs, tokens) do
    @minimums
    |> Map.keys()
    |> Enum.sort()
    |> Enum.reduce_while({:ok, %{}}, fn pair, {:ok, acc} ->
      case report_pair(pair, pairs, tokens) do
        {:ok, entries} -> {:cont, {:ok, Map.put(acc, pair, entries)}}
        {:error, error} -> {:halt, {:error, error}}
      end
    end)
  end

  defp report_pair(pair, pairs, tokens) do
    case Map.fetch(pairs, pair) do
      {:ok, schemes} ->
        with {:ok, minimum} <- minimum(pair) do
          scheme_entries(pair, schemes, minimum, tokens)
        end

      :error ->
        {:error, missing_pair(pair)}
    end
  end

  defp missing_pair(pair) do
    invalid("Contrast pair is missing", %{
      pair: pair,
      fix: "Declare all eight pairs: #{Enum.join(Enum.sort(Map.keys(@minimums)), ", ")}"
    })
  end

  defp check_pair_keys(pairs) do
    case Map.keys(pairs) -- Map.keys(@minimums) do
      [] ->
        :ok

      unknown ->
        {:error,
         invalid("Unknown contrast pair", %{
           pairs: unknown,
           fix: "Use one of the eight declared pairs"
         })}
    end
  end

  defp minimum(pair) do
    case Map.fetch(@minimums, pair) do
      {:ok, minimum} ->
        {:ok, minimum}

      :error ->
        {:error,
         invalid("Unknown contrast pair", %{
           pair: pair,
           fix: "Use one of the eight declared pairs"
         })}
    end
  end

  defp scheme_entries(pair, schemes, minimum, tokens) when is_map(schemes) do
    if schemes |> Map.keys() |> Enum.sort() == @schemes do
      reduce_schemes(@schemes, pair, schemes, minimum, tokens)
    else
      {:error,
       invalid("Contrast pair must declare light and dark", %{
         pair: pair,
         fix: "Add both light and dark to every pair"
       })}
    end
  end

  defp scheme_entries(pair, _schemes, _minimum, _tokens) do
    {:error,
     invalid("Contrast pair must be a scheme map", %{pair: pair, fix: "Add light and dark maps"})}
  end

  defp reduce_schemes(names, pair, schemes, minimum, tokens) do
    Enum.reduce_while(names, {:ok, %{}}, fn scheme, {:ok, acc} ->
      case scheme_entry(pair, scheme, schemes[scheme], minimum, tokens) do
        {:ok, entry} -> {:cont, {:ok, Map.put(acc, scheme, entry)}}
        {:error, error} -> {:halt, {:error, error}}
      end
    end)
  end

  defp scheme_entry(pair, scheme, spec, minimum, tokens) do
    with {:ok, text} <- pair_token(tokens, pair, scheme, "text"),
         {:ok, ground} <- pair_token(tokens, pair, scheme, "ground"),
         {:ok, stated} <- stated(pair, scheme, spec) do
      ratio = ratio(color_value(text), color_value(ground))
      ok? = abs(ratio - stated) <= @tolerance and ratio + 1.0e-9 >= minimum

      {:ok, %{ratio: ratio, stated: stated, minimum: minimum, ok?: ok?}}
    end
  end

  defp pair_token(tokens, pair, scheme, role) do
    path = "color.contrast-pairs.#{pair}.#{scheme}.#{role}"

    case Map.fetch(tokens, path) do
      {:ok, %{value: %{components: _}} = token} ->
        {:ok, token}

      {:ok, %{resolved: %{components: _}} = token} ->
        {:ok, token}

      {:ok, _token} ->
        {:error,
         invalid("Contrast pair role is not a color", %{path: path, fix: "Use a color token"})}

      :error ->
        {:error, invalid("Contrast pair token is missing", %{path: path, fix: "Add #{path}"})}
    end
  end

  defp color_value(%{value: %{components: _} = value}), do: value
  defp color_value(%{resolved: value}), do: value

  defp stated(pair, scheme, spec) when is_map(spec) do
    case spec["contrast"] do
      value when is_number(value) ->
        {:ok, value * 1.0}

      _ ->
        {:error,
         invalid("Contrast pair is missing its numeric annotation", %{
           pair: pair,
           scheme: scheme,
           fix: "Add contrast: <ratio> under the pair and scheme"
         })}
    end
  end

  defp stated(pair, scheme, _spec) do
    {:error,
     invalid("Contrast pair scheme must be a map", %{
       pair: pair,
       scheme: scheme,
       fix: "Add a text, ground and contrast map"
     })}
  end

  defp failures(report) do
    for {pair, schemes} <- report,
        {scheme, entry} <- schemes,
        entry.ok? == false,
        do: {pair, scheme}
  end

  defp luminance(red, green, blue) do
    0.2126 * channel(red) + 0.7152 * channel(green) + 0.0722 * channel(blue)
  end

  defp channel(component) when component <= 0.04045, do: component / 12.92

  defp channel(component), do: :math.pow((component + 0.055) / 1.055, 2.4)

  defp hex_components("#" <> digits) when byte_size(digits) == 6 do
    if String.match?(digits, ~r/\A[0-9A-Fa-f]{6}\z/) do
      {:ok, for(<<pair::binary-size(2) <- digits>>, do: String.to_integer(pair, 16) / 255)}
    else
      :error
    end
  end

  defp hex_components(_hex), do: :error

  defp invalid(message, details), do: Error.new(:canon_invalid, message, details)
end
