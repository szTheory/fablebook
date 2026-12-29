defmodule Fablebook.CatalogComponents.Foundations.Palette do
  @moduledoc false

  import Fablebook.CatalogComponents.Foundations.Format

  @share ~r/About (\d+)% of a (?:light|dark) screen/
  @share_sentence ~r/\s*About \d+% of a (?:light|dark) screen\.?/
  @label_width 12

  @color_order [
    "color.light.paper",
    "color.light.card",
    "color.light.ink",
    "color.light.steel",
    "color.light.hairline",
    "color.dark.night",
    "color.dark.panel",
    "color.dark.fog",
    "color.dark.steel-light",
    "color.dark.night-line",
    "color.secondary.slate",
    "color.secondary.mist",
    "color.secondary.control-edge",
    "color.secondary.control-edge-night"
  ]

  @schemes [{"light", "Light"}, {"dark", "Dark"}]
  @signals [{"signal", "Signal"}, {"signal-deep", "Display accent"}]
  @status_order ["delivered", "delayed", "failed", "in-transit"]

  def share(%{description: text}) when is_binary(text) do
    case Regex.run(@share, text) do
      [_, digits] -> String.to_integer(digits)
      nil -> nil
    end
  end

  def share(_token), do: nil

  def widths(shares) do
    missing = Enum.count(shares, &is_nil/1)
    rest = 100 - Enum.sum(Enum.reject(shares, &is_nil/1))

    cond do
      missing == 0 and rest == 0 -> {:declared, shares}
      missing == 1 and rest > 0 -> {:declared, Enum.map(shares, &(&1 || rest))}
      true -> {:equal, Enum.map(shares, fn _ -> 100 / length(shares) end)}
    end
  end

  def view(%{tokens: tokens} = canon) do
    colors =
      for {path, %{type: "color"} = token} <- tokens,
          into: %{},
          do: {path, own_description(token)}

    ordered =
      colors
      |> Map.values()
      |> Enum.sort_by(fn token ->
        {Enum.find_index(@color_order, &(&1 == token.path)), token.path}
      end)

    %{
      gamuts: gamuts(canon, colors, ordered),
      secondary: secondary(ordered),
      signals: signals(colors),
      statuses: statuses(colors)
    }
  end

  defp gamuts(canon, colors, ordered) do
    for {scheme, label} <- @schemes,
        prefix = "color.#{scheme}.",
        core = family(ordered, prefix),
        core != [] do
      ink_path = ink_path(canon, scheme)
      ink = ink_path && color_hex_at(colors, ink_path)

      %{scheme: scheme, label: label, ink: ink, segments: segments(core, prefix, ink_path)}
    end
  end

  defp segments(tokens, prefix, ink_path) do
    {kind, widths} = tokens |> Enum.map(&share/1) |> widths()

    tokens
    |> Enum.zip(widths)
    |> Enum.map_reduce(0, fn {token, width}, x ->
      share = if kind == :declared, do: width
      labelled? = share && width >= @label_width && ink_path && token.path != ink_path

      segment = %{
        path: token.path,
        name: name(token.path, prefix),
        hex: color_hex(token),
        role: role(token),
        share: share,
        x: x,
        width: width,
        label_x: if(labelled?, do: x + width / 2)
      }

      {segment, x + width}
    end)
    |> elem(0)
  end

  defp secondary(ordered) do
    for token <- family(ordered, "color.secondary.") do
      %{
        path: token.path,
        name: name(token.path, "color.secondary."),
        hex: color_hex(token),
        role: role(token)
      }
    end
  end

  defp signals(colors) do
    for {key, name} <- @signals,
        present =
          for(
            {scheme, label} <- @schemes,
            token = colors["color.signal.#{key}.#{scheme}"],
            do: {label, token}
          ),
        present != [] do
      [{_, first} | _] = present
      width = div(100, length(present))

      halves =
        for {{label, token}, index} <- Enum.with_index(present) do
          %{
            scheme: label,
            path: token.path,
            hex: color_hex(token),
            x: index * width,
            width: width
          }
        end

      %{name: name, role: role(first), halves: halves}
    end
  end

  defp statuses(colors) do
    colors
    |> Map.keys()
    |> Enum.flat_map(fn
      "color.status." <> rest -> [rest |> String.split(".") |> hd()]
      _path -> []
    end)
    |> Enum.uniq()
    |> Enum.sort_by(fn status -> {Enum.find_index(@status_order, &(&1 == status)), status} end)
    |> Enum.flat_map(fn status ->
      case chips(colors, "color.status.#{status}.") do
        [] -> []
        chips -> [%{word: humanize(status), chips: chips}]
      end
    end)
  end

  defp chips(colors, prefix) do
    for {scheme, _label} <- @schemes,
        chip = colors["#{prefix}chip-#{scheme}"],
        text = colors["#{prefix}text-#{scheme}"] do
      %{
        scheme: scheme,
        chip_path: chip.path,
        chip: color_hex(chip),
        text_path: text.path,
        text: color_hex(text)
      }
    end
  end

  defp family(tokens, prefix), do: Enum.filter(tokens, &String.starts_with?(&1.path, prefix))

  defp ink_path(%{scheme: %{schemes: schemes}}, scheme),
    do: get_in(schemes, [scheme, "color", "ink", :path])

  defp ink_path(_canon, _scheme), do: nil

  # A group or file description is inherited by its tokens and is not a color's role.
  defp own_description(%{raw: raw} = token) when not is_map_key(raw, "$description"),
    do: %{token | description: nil}

  defp own_description(token), do: token

  defp role(%{description: text}) when is_binary(text) do
    case text |> String.replace(@share_sentence, "") |> String.trim() do
      "" -> nil
      role -> role
    end
  end

  defp role(_token), do: nil

  defp name(path, prefix) do
    path
    |> String.replace_prefix(prefix, "")
    |> String.replace(".", " · ")
    |> humanize()
  end
end
