defmodule Fablebook.CatalogComponents.Foundations.Palette do
  @moduledoc false

  use Phoenix.Component

  import Fablebook.CatalogComponents.Foundations.Format

  alias Fablebook.Canon.Contrast

  @share ~r/About (\d+(?:\.\d+)?)% of a (?:light|dark) screen/
  @share_sentence ~r/\s*About \d+(?:\.\d+)?% of a (?:light|dark) screen\.?/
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

  attr :canon, :map, required: true
  attr :signal_note, :string, default: nil

  def palette(assigns) do
    view = view(assigns.canon)

    assigns =
      assigns
      |> assign(:view, view)
      |> assign(:fields, view.secondary ++ view.other)
      |> assign(:intro, intro(view.gamuts))
      |> assign(:empty?, Enum.all?(Map.values(view), &(&1 == [])))

    ~H"""
    <h2 id="foundations-palette">Palette</h2>
    <p :if={@empty?} class="foundations-empty">No color tokens are declared in this canon.</p>
    <p :if={@view.gamuts != []} class="foundations-intro">{@intro}</p>
    <div :for={gamut <- @view.gamuts} class="foundations-gamut" data-scheme={gamut.scheme}>
      <p class="foundations-gamut-label">{gamut.label}</p>
      <svg class="foundations-gamut-band" width="100%" height="56" aria-hidden="true">
        <svg width="100%" height="100%" viewBox="0 0 100 12" preserveAspectRatio="none">
          <rect
            :for={segment <- gamut.segments}
            data-token={segment.path}
            x={segment.x}
            width={segment.width}
            height="12"
            fill={segment.hex}
          />
        </svg>
        <text
          :for={segment <- gamut.segments}
          :if={segment.label_x}
          x={"#{segment.label_x}%"}
          y="50%"
          text-anchor="middle"
          dominant-baseline="central"
          fill={gamut.ink}
        >
          {segment.share}%
        </text>
      </svg>
      <dl class="foundations-gamut-legend">
        <div :for={segment <- gamut.segments} class="foundations-legend-row">
          <dt>
            <svg class="foundations-legend-chip" width="16" height="16" aria-hidden="true">
              <rect width="100%" height="100%" fill={segment.hex} />
            </svg>
            {segment.name}
          </dt>
          <dd class="foundations-share">{values(segment)}</dd>
          <dd :if={segment.role} class="foundations-color-role">{segment.role}</dd>
        </div>
      </dl>
    </div>

    <h3 :if={@fields != [] or @view.signals != []} class="foundations-subheading">
      Supporting colors
    </h3>
    <ul :if={@fields != []} class="foundations-fields">
      <li :for={color <- @fields} class="foundations-field">
        <svg class="foundations-field-color" aria-hidden="true">
          <rect data-token={color.path} width="100%" height="100%" fill={color.hex} />
        </svg>
        <p class="foundations-field-name">{color.name}</p>
        <p class="foundations-share">{color.hex}</p>
        <p :if={color.role} class="foundations-color-role">{color.role}</p>
      </li>
    </ul>
    <ul :if={@view.signals != []} class="foundations-fields">
      <li :for={signal <- @view.signals} class="foundations-field">
        <svg class="foundations-field-color" aria-hidden="true">
          <rect
            :for={half <- signal.halves}
            data-token={half.path}
            x={"#{half.x}%"}
            width={"#{half.width}%"}
            height="100%"
            fill={half.hex}
          />
        </svg>
        <p class="foundations-field-name">{signal.name}</p>
        <p class="foundations-share">{scheme_values(signal.halves)}</p>
        <p :if={signal.role} class="foundations-color-role">{signal.role}</p>
      </li>
    </ul>
    <p :if={@view.signals != [] and @signal_note} class="foundations-note">{@signal_note}</p>

    <h3 :if={@view.statuses != []} class="foundations-subheading">Status</h3>
    <div :if={@view.statuses != []} class="foundations-status-strip">
      <div :for={status <- @view.statuses} class="foundations-status-row">
        <div :for={chip <- status.chips}>
          <svg
            class="foundations-chip"
            width={status.width}
            height="24"
            role="img"
            aria-label={"#{status.word}, #{chip.scheme}"}
          >
            <rect data-token={chip.chip_path} width={status.width} height="24" rx="4" fill={chip.chip} />
            <text
              data-token={chip.text_path}
              x={div(status.width, 2)}
              y="12"
              text-anchor="middle"
              dominant-baseline="central"
              fill={chip.text}
            >
              {status.word}
            </text>
          </svg>
          <p class="foundations-share">
            {status.word} · {chip.scheme} · text {chip.text} on chip {chip.chip}
          </p>
        </div>
      </div>
    </div>
    """
  end

  def share(%{description: text}) when is_binary(text) do
    case Regex.run(@share, text) do
      [_, digits] -> to_number(digits)
      nil -> nil
    end
  end

  def share(_token), do: nil

  def widths(shares) do
    missing = Enum.count(shares, &is_nil/1)
    rest = tidy(100 - Enum.sum(Enum.reject(shares, &is_nil/1)))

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

    named = %{
      gamuts: gamuts(canon, colors, ordered),
      secondary: fields(family(ordered, "color.secondary."), "color.secondary."),
      signals: signals(colors),
      statuses: statuses(colors)
    }

    Map.put(named, :other, other(ordered, named))
  end

  # Contrast pairs have their own section; any other color no group draws is still shown.
  defp other(ordered, named) do
    drawn = drawn_paths(named)

    ordered
    |> Enum.reject(
      &(MapSet.member?(drawn, &1.path) or String.starts_with?(&1.path, "color.contrast-pairs."))
    )
    |> fields("color.")
  end

  defp drawn_paths(%{gamuts: gamuts, secondary: secondary, signals: signals, statuses: statuses}) do
    MapSet.new(
      Enum.flat_map(gamuts, fn gamut -> Enum.map(gamut.segments, & &1.path) end) ++
        Enum.map(secondary, & &1.path) ++
        Enum.flat_map(signals, fn signal -> Enum.map(signal.halves, & &1.path) end) ++
        Enum.flat_map(statuses, fn status ->
          Enum.flat_map(status.chips, &[&1.chip_path, &1.text_path])
        end)
    )
  end

  defp gamuts(canon, colors, ordered) do
    for {scheme, label} <- @schemes,
        prefix = "color.#{scheme}.",
        core = family(ordered, prefix),
        core != [] do
      ink_path = ink_path(canon, scheme)
      ink = ink_path && color_hex_at(colors, ink_path)

      {kind, segments} = segments(core, prefix, ink)

      %{
        scheme: scheme,
        label: label,
        ink: ink,
        proportional?: kind == :declared,
        segments: segments
      }
    end
  end

  defp segments(tokens, prefix, ink) do
    {kind, widths} = tokens |> Enum.map(&share/1) |> widths()

    {segments, _end} =
      tokens
      |> Enum.zip(widths)
      |> Enum.map_reduce(0, fn {token, width}, x ->
        share = if kind == :declared, do: width
        # The label is drawn in ink, so only a segment that ink reads on takes one.
        labelled? =
          share && width >= @label_width && ink && Contrast.ratio(ink, color_hex(token)) >= 4.5

        segment = %{
          path: token.path,
          name: name(token.path, prefix),
          hex: color_hex(token),
          role: role(token, kind),
          share: share,
          x: x,
          width: width,
          label_x: if(labelled?, do: x + width / 2)
        }

        {segment, x + width}
      end)

    {kind, segments}
  end

  defp fields(tokens, prefix) do
    for token <- tokens do
      %{
        path: token.path,
        name: name(token.path, prefix),
        hex: color_hex(token),
        role: role(token, :field)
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

      %{name: name, role: role(first, :field), halves: halves}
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
        [] ->
          []

        chips ->
          word = humanize(status)
          [%{word: word, width: chip_width(word), chips: chips}]
      end
    end)
  end

  # SVG cannot size to its text, so the chip allows 8px a character and 8px of padding a side.
  defp chip_width(word), do: max(96, String.length(word) * 8 + 16)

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

  defp values(%{share: nil, hex: hex}), do: hex
  defp values(%{share: share, hex: hex}), do: "#{share}% · #{hex}"

  defp scheme_values(halves), do: Enum.map_join(halves, " · ", &"#{&1.scheme} #{&1.hex}")

  defp family(tokens, prefix), do: Enum.filter(tokens, &String.starts_with?(&1.path, prefix))

  defp ink_path(%{scheme: %{schemes: schemes}}, scheme),
    do: get_in(schemes, [scheme, "color", "ink", :path])

  defp ink_path(_canon, _scheme), do: nil

  # A group or file description is inherited by its tokens and is not a color's role.
  defp own_description(%{raw: raw} = token) when not is_map_key(raw, "$description"),
    do: %{token | description: nil}

  defp own_description(token), do: token

  # Only a segment that prints its share drops the sentence that declared it.
  defp role(%{description: text}, :declared) when is_binary(text),
    do: text |> String.replace(@share_sentence, "") |> present()

  defp role(%{description: text}, _kind) when is_binary(text), do: present(text)
  defp role(_token, _kind), do: nil

  defp present(text) do
    case String.trim(text) do
      "" -> nil
      trimmed -> trimmed
    end
  end

  defp intro(gamuts) do
    if Enum.all?(gamuts, & &1.proportional?),
      do:
        "The colors this Book renders with. Each band shows how much of a screen a color carries.",
      else: "The colors this Book renders with."
  end

  defp to_number(digits) do
    case Integer.parse(digits) do
      {integer, ""} -> integer
      _decimal -> String.to_float(digits)
    end
  end

  # Decimal shares add up with float noise, which is neither a gap nor a digit to print.
  defp tidy(value) when is_float(value) do
    rounded = Float.round(value, 6)
    if rounded == trunc(rounded), do: trunc(rounded), else: rounded
  end

  defp tidy(value), do: value

  defp name(path, prefix) do
    path
    |> String.replace_prefix(prefix, "")
    |> String.replace(".", " · ")
    |> humanize()
  end
end
