defmodule Fablebook.CatalogComponents.Foundations.Palette do
  @moduledoc false

  use Phoenix.Component

  import Fablebook.CatalogComponents.Foundations.Format

  alias Fablebook.Canon.Contrast

  @share ~r/About (\d+(?:\.\d+)?)% of a (?:light|dark) screen/
  @share_sentence ~r/\s*About \d+(?:\.\d+)?% of a (?:light|dark) screen\.?/
  # A segment this wide holds its own name; a narrower one is called out below the band.
  @inside_width 24
  @band_height 160
  @row_height 24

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
      |> assign(:schemes, @schemes)
      |> assign(:band_height, @band_height)
      |> assign(:values, token_values(assigns.canon, view))
      |> assign(:empty?, Enum.all?(Map.values(view), &(&1 == [])))

    ~H"""
    <h2 id="foundations-palette">Palette</h2>
    <p :if={@empty?} class="foundations-empty">No color tokens are declared in this canon.</p>
    <p
      :if={@view.gamuts != [] and Enum.all?(@view.gamuts, & &1.proportional?)}
      class="foundations-intro"
    >
      Each band shows how much of a screen a color carries.
    </p>
    <.gamut :for={gamut <- @view.gamuts} gamut={gamut} height={@band_height} />

    <h3 :if={@fields != [] or @view.signals != []} class="foundations-subheading">
      Supporting colors
    </h3>
    <ul :if={@fields != []} class="foundations-supporting">
      <li :for={color <- @fields}>
        <svg class="foundations-dot" width="32" height="32" aria-hidden="true">
          <circle data-token={color.path} cx="16" cy="16" r="15.5" fill={color.hex} />
        </svg>
        <p class="foundations-field-name">{color.name}</p>
        <p class="foundations-share">{color.hex}</p>
      </li>
    </ul>
    <ul :if={@view.signals != []} class="foundations-supporting">
      <li :for={signal <- @view.signals}>
        <svg
          class="foundations-dot"
          width={8 + 24 * length(signal.halves)}
          height="32"
          aria-hidden="true"
        >
          <circle
            :for={{half, index} <- Enum.with_index(signal.halves)}
            data-token={half.path}
            cx={16 + 24 * index}
            cy="16"
            r="15.5"
            fill={half.hex}
          />
        </svg>
        <p class="foundations-field-name">{signal.name}</p>
        <p class="foundations-share">{scheme_values(signal.halves)}</p>
      </li>
    </ul>
    <p :if={@view.signals != [] and @signal_note} class="foundations-note">{@signal_note}</p>

    <h3 :if={@view.statuses != []} class="foundations-subheading">Status</h3>
    <div :if={@view.statuses != []} class="foundations-status-strip">
      <div
        :for={{scheme, label} <- @schemes}
        :if={Enum.any?(@view.statuses, &chip(&1, scheme))}
        class="foundations-status-row"
      >
        <p class="foundations-gamut-label" aria-hidden="true">{label}</p>
        <%= for status <- @view.statuses, chip = chip(status, scheme) do %>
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
        <% end %>
      </div>
    </div>

    <details :if={@values != []} class="foundations-tokens">
      <summary>Color token values</summary>
      <dl>
        <div :for={token <- @values}>
          <dt>{token.path}</dt>
          <dd class="foundations-token-hex">{token.hex}</dd>
          <dd :if={token.role}>{token.role}</dd>
        </div>
      </dl>
    </details>
    """
  end

  attr :gamut, :map, required: true
  attr :height, :integer, required: true

  # The band is the picture; the list beside it says the same to a screen reader.
  defp gamut(assigns) do
    ~H"""
    <div class="foundations-gamut" data-scheme={@gamut.scheme}>
      <p class="foundations-gamut-label">{@gamut.label}</p>
      <svg class="foundations-gamut-band" width="100%" height={@height} aria-hidden="true">
        <svg width="100%" height="100%" viewBox="0 0 100 12" preserveAspectRatio="none">
          <rect
            :for={segment <- @gamut.segments}
            data-token={segment.path}
            x={segment.x}
            width={segment.width}
            height="12"
            fill={segment.hex}
          />
        </svg>
        <svg
          :for={segment <- @gamut.segments}
          :if={segment.inside?}
          class="foundations-gamut-inside"
          x={"#{segment.x}%"}
          overflow="visible"
          fill={@gamut.ink}
        >
          <text class="foundations-gamut-name" x="8" y="24">{segment.name}</text>
          <text class="foundations-gamut-hex" x="8" y="44">{segment.hex}</text>
          <text :if={segment.share} class="foundations-gamut-share" x="8" y={@height - 12}>
            {segment.share}%
          </text>
        </svg>
      </svg>
      <svg
        :if={@gamut.rows > 0}
        class="foundations-gamut-callouts"
        width="100%"
        height={row_y(@gamut.rows) + 12}
        aria-hidden="true"
      >
        <svg
          :for={segment <- @gamut.segments}
          :if={segment.row}
          class="foundations-callout"
          x={"#{segment.center}%"}
          overflow="visible"
        >
          <path d={leader(segment)} />
          <text
            x={if segment.anchor == "end", do: -12, else: 12}
            y={row_y(segment.row)}
            text-anchor={segment.anchor}
            dominant-baseline="central"
          >
            <tspan class="foundations-gamut-name">{segment.name}</tspan>
            <tspan :if={segment.share} dx="6">{segment.share}%</tspan>
            <tspan class="foundations-gamut-hex" dx="6">{segment.hex}</tspan>
          </text>
        </svg>
      </svg>
      <ul class="visually-hidden">
        <li :for={segment <- @gamut.segments}>{spoken(segment)}</li>
      </ul>
    </div>
    """
  end

  defp row_y(row), do: @row_height * row - 8

  defp leader(%{row: row, anchor: anchor}),
    do: "M0 0V#{row_y(row)}h#{if anchor == "end", do: -8, else: 8}"

  defp spoken(%{name: name, share: nil, hex: hex}), do: "#{name}, #{hex}"
  defp spoken(%{name: name, share: share, hex: hex}), do: "#{name}, #{share}%, #{hex}"

  defp chip(status, scheme), do: Enum.find(status.chips, &(&1.scheme == scheme))

  # Every color token by name, for the reader who wants the value and not the picture.
  defp token_values(%{tokens: tokens}, view) do
    declared =
      for gamut <- view.gamuts,
          gamut.proportional?,
          segment <- gamut.segments,
          into: MapSet.new() do
        segment.path
      end

    for {path, %{type: "color"} = token} <- Enum.sort_by(tokens, &order/1),
        not String.starts_with?(path, "color.contrast-pairs.") do
      kind = if MapSet.member?(declared, path), do: :declared, else: :field
      %{path: path, hex: color_hex(token), role: role(own_description(token), kind)}
    end
  end

  defp order({path, _token}), do: {Enum.find_index(@color_order, &(&1 == path)), path}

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
      |> Enum.sort_by(&order({&1.path, &1}))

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
        segments: segments,
        rows: Enum.count(segments, & &1.row)
      }
    end
  end

  # Widest first, so the narrow colors gather at one end where their callouts can stair down.
  defp segments(tokens, prefix, ink) do
    {kind, widths} = tokens |> Enum.map(&share/1) |> widths()

    {segments, _end} =
      tokens
      |> Enum.zip(widths)
      |> Enum.sort_by(fn {_token, width} -> width end, :desc)
      |> Enum.map_reduce(0, fn {token, width}, x ->
        name = name(token.path, prefix)

        segment = %{
          path: token.path,
          name: name,
          hex: color_hex(token),
          role: role(token, kind),
          share: if(kind == :declared, do: width),
          x: x,
          width: width,
          center: tidy(x + width / 2),
          inside?: inside?(name, width, ink, color_hex(token))
        }

        {segment, tidy(x + width)}
      end)

    {kind, call_out(segments)}
  end

  # A name needs about three points of width a character on a phone, and ink that reads on it.
  defp inside?(name, width, ink, hex),
    do:
      width >= @inside_width and String.length(name) * 3 <= width and is_binary(ink) and
        Contrast.ratio(ink, hex) >= 4.5

  # Each callout takes its own row. Past the middle a label reads leftwards and each row is
  # deeper than the one to its left, so no leader crosses a label. Before it, the mirror.
  defp call_out(segments) do
    {leading, trailing} =
      segments |> Enum.reject(& &1.inside?) |> Enum.split_with(&(&1.center < 50))

    rows =
      (Enum.reverse(leading) ++ trailing)
      |> Enum.with_index(1)
      |> Map.new(fn {segment, row} -> {segment.path, row} end)

    Enum.map(segments, fn segment ->
      Map.merge(segment, %{
        row: rows[segment.path],
        anchor: if(segment.center < 50, do: "start", else: "end")
      })
    end)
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

  defp scheme_values(halves),
    do: Enum.map_join(halves, " · ", &"#{&1.hex} #{String.downcase(&1.scheme)}")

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
