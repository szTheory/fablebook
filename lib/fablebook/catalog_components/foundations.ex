defmodule Fablebook.CatalogComponents.Foundations do
  @moduledoc false

  use Phoenix.Component

  @color_groups [
    {"color.light.", "Light"},
    {"color.dark.", "Dark"},
    {"color.secondary.", "Secondary"},
    {"color.signal.", "Signal"},
    {"color.status.", "Status"}
  ]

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

  @role_order [
    {"space-1", "space"},
    {"space-2", "space"},
    {"space-3", "space"},
    {"space-4", "space"},
    {"console", "radius"},
    {"press", "motion"},
    {"enter", "motion"}
  ]

  @contrast_order [
    "body",
    "descriptor",
    "caption",
    "application-copy",
    "hero",
    "link",
    "focus",
    "artwork"
  ]

  @specimen_samples %{
    "typography.display" => "Logistify",
    "typography.heading" => "Dispatch board",
    "typography.body" => "One consignment, one id.",
    "typography.dense-text" => "LGX-0417-DE · Today",
    "typography.label" => "STATUS",
    "typography.ids-and-codes" => "LGX-0417-DE"
  }

  attr :catalog, :map, required: true
  attr :canon, :map, required: true
  attr :scenario_path, :any, required: true

  attr :sections, :list, default: [:tokens, :glossary, :personas, :jobs, :contrast]

  def foundations(assigns) do
    canon = assigns.canon
    section_titles = section_titles(canon)
    job_titles = job_titles(canon)
    scenarios = Enum.flat_map(assigns.catalog.stories, & &1.scenarios)
    book = Map.get(assigns.catalog, :book, %{})
    illustrations = Map.get(book, :persona_illustrations, %{})
    term_icons = Map.get(book, :term_icons, %{})
    term_groups = Map.get(book, :term_groups, [])
    personas = persona_cards(canon, illustrations, job_titles, section_titles)
    jobs = job_cards(canon, citations_by(scenarios, :job), section_titles)

    assigns =
      assigns
      |> assign(:color_groups, color_groups(canon.tokens))
      |> assign(:specimens, specimens(canon.tokens))
      |> assign(:font_line, font_line(canon.tokens))
      |> assign(:role_rows, role_rows(canon.scheme))
      |> assign(:glossary, glossary_groups(canon, term_icons, term_groups))
      |> assign(:persona_cards, personas)
      |> assign(:job_cards, jobs)
      |> assign(:job_groups, job_groups(personas, jobs))
      |> assign(:orphan_jobs, orphan_jobs(personas, jobs))
      |> assign(:contrast_rows, contrast_rows(canon))
      |> assign(:provenance, canon.provenance)

    ~H"""
    <div class="foundations">
      <section
        :if={:tokens in @sections}
        class="foundations-section"
        aria-labelledby="foundations-tokens"
      >
        <h2 id="foundations-tokens">Color</h2>
        <p :if={@color_groups == []} class="foundations-empty">
          No color tokens are declared in this canon.
        </p>
        <div :for={{label, tokens, prefix} <- @color_groups} class="foundations-color-group">
          <h3 class="foundations-group-label">{label}</h3>
          <ul class="foundations-swatch-grid">
            <li :for={token <- tokens} class="foundations-swatch">
              <svg class="foundations-swatch-color" aria-hidden="true">
                <rect width="100%" height="100%" rx="8" fill={color_hex(token)} />
              </svg>
              <span class="foundations-color-name">{color_name(token.path, prefix)}</span>
              <code class="foundations-token-value">{color_hex(token)}</code>
            </li>
          </ul>
          <p :if={label == "Signal"} class="foundations-note">Orange is artwork, never a status.</p>
        </div>

        <h2 id="foundations-type" class="foundations-subheading">Typography</h2>
        <p :if={@specimens == []} class="foundations-empty">
          No type tokens are declared in this canon.
        </p>
        <p :if={@specimens != []} class="foundations-font-line">{@font_line}</p>
        <ul :if={@specimens != []} class="foundations-type-list">
          <li :for={specimen <- @specimens} class="foundations-type-row">
            <p class="foundations-type-meta">
              <span class="foundations-type-name">{specimen.key}</span>
              <span class="foundations-type-values">{specimen.values}</span>
            </p>
            <svg class="foundations-type-specimen" aria-hidden="true">
              <text
                x="0"
                y="48"
                font-family={specimen.family}
                font-size={specimen.size}
                font-weight={specimen.weight}
                letter-spacing={specimen.tracking}
              >
                {specimen.sample}
              </text>
            </svg>
          </li>
        </ul>

        <h2 class="foundations-subheading">Spacing, corners and motion</h2>
        <p :if={@role_rows == []} class="foundations-empty">
          No spacing, radius or motion roles are declared in this canon.
        </p>
        <dl :if={@role_rows != []} class="foundations-role-list">
          <div :for={row <- @role_rows} class="foundations-role-row">
            <dt>{row.label}</dt>
            <dd>
              <svg :if={row.size} viewBox="0 0 32 24" width="32" height="24" aria-hidden="true">
                <rect x="0" y="0" width={row.size} height="24" rx={row.radius} fill="currentColor" />
              </svg>
              <span>{row.value}</span>
            </dd>
          </div>
        </dl>
      </section>

      <section
        :if={:glossary in @sections}
        class="foundations-section"
        id="foundations-glossary"
        aria-label="Domain language"
      >
        <p :if={@glossary == []} class="foundations-empty">
          No terms are declared in this canon.
        </p>
        <div :for={{title, rows} <- @glossary} class="foundations-term-group">
          <h2 :if={title}>{title}</h2>
          <dl class="foundations-glossary-list">
            <div :for={row <- rows} class="foundations-glossary-row">
              <dt class="foundations-glossary-term">
                <svg :if={row.icon} class="term-icon" viewBox="0 0 24 24" width="24" height="24" aria-hidden="true" focusable="false">
                  <path d={row.icon} />
                </svg>
                <span class="foundations-glossary-word">{row.term}</span>
                <.status_badge :if={row.status == "confirmed"} status={row.status} />
              </dt>
              <dd class="foundations-glossary-body">
                <p
                  :for={paragraph <- row.paragraphs}
                  class="foundations-glossary-definition"
                >
                  {paragraph}
                </p>
              </dd>
            </div>
          </dl>
        </div>
      </section>

      <section
        :if={:personas in @sections}
        class="foundations-section"
        id="foundations-personas"
        aria-label="Personas"
      >
        <h2 :if={length(@sections) > 1}>Personas</h2>
        <p :if={@persona_cards == []} class="foundations-empty">
          No personas are declared in this canon.
        </p>
        <ul :if={@persona_cards != []} class="foundations-card-grid">
          <li :for={card <- @persona_cards}>
            <article
              class="foundations-card"
              data-kind="persona"
              id={"canon-#{card.entry.id}"}
              tabindex="-1"
            >
              <div :if={card.illustration} class="persona-illustration">
                {card.illustration.(%{})}
              </div>
              <div>
                <div class="foundations-card-header">
                  <h2 class="foundations-card-title">{card.title}</h2>
                  <.status_badge :if={card.entry.status == "confirmed"} status={card.entry.status} />
                </div>
                <p :if={card.section} class="foundations-card-meta">{card.section}</p>
                <p :for={paragraph <- card.paragraphs} class="foundations-card-body">
                  {paragraph}
                </p>
              </div>
            </article>
          </li>
        </ul>
      </section>

      <section
        :if={:jobs in @sections}
        class="foundations-section"
        id="foundations-jobs"
        aria-label="Jobs to be done"
      >
        <h2 :if={length(@sections) > 1}>Jobs to be done</h2>
        <p :if={@job_cards == []} class="foundations-empty">
          No jobs are declared in this canon.
        </p>
        <div :for={group <- @job_groups} class="foundations-job-group">
          <h2 class="foundations-job-persona">{group.persona.title}</h2>
          <.job_card card={group.job} scenario_path={@scenario_path} />
        </div>
        <div :if={@orphan_jobs != []} class="foundations-job-group">
          <h2 class="foundations-job-persona">Not tied to a persona</h2>
          <.job_card :for={card <- @orphan_jobs} card={card} scenario_path={@scenario_path} />
        </div>
      </section>

      <section
        :if={:contrast in @sections}
        class="foundations-section"
        aria-labelledby="foundations-contrast"
      >
        <h2 id="foundations-contrast">Contrast pairs</h2>
        <p :if={@contrast_rows == []} class="foundations-empty">
          No contrast pairs are declared in this canon.
        </p>
        <div :if={@contrast_rows != []}>
          <ul class="foundations-contrast-list">
            <li :for={row <- @contrast_rows} class="foundations-contrast-row">
              <div class="foundations-contrast-header">
                <h3 class="foundations-contrast-pair">{humanize(row.pair)}</h3>
                <p class="foundations-contrast-minimum">Minimum {row.minimum}</p>
              </div>
              <div class="foundations-contrast-samples">
                <div
                  :for={{scheme, sample} <- [{"Light", row.light}, {"Dark", row.dark}]}
                  class="foundations-contrast-sample-row"
                >
                  <svg class="foundations-contrast-sample" aria-hidden="true">
                    <rect width="100%" height="100%" rx="8" fill={sample.ground} />
                    <text x="16" y="38" font-size="20" fill={sample.text}>Aa</text>
                  </svg>
                  <p class="foundations-contrast-values">
                    <span class="foundations-contrast-scheme">{scheme}</span>
                    <span>{sample.stated}</span>
                  </p>
                  <.status_badge :if={sample.status != "pass"} status={sample.status} />
                </div>
              </div>
            </li>
          </ul>
        </div>
      </section>

      <p :for={notice <- @provenance["notices"]} :if={:tokens in @sections} class="foundations-notice">{notice}</p>
    </div>
    """
  end

  attr :status, :string, required: true

  defp status_badge(assigns) do
    ~H"""
    <span class="foundations-status" data-status={@status}>{@status}</span>
    """
  end

  attr :citing, :list, required: true
  attr :scenario_path, :any, required: true

  defp citations(assigns) do
    assigns =
      assigns
      |> assign(
        :heading,
        "Appears in #{length(assigns.citing)} #{scenario_count_label(assigns.citing)}"
      )

    ~H"""
    <h4 :if={@citing != []} class="foundations-citations-heading">{@heading}</h4>
    <ul :if={@citing != []} class="foundations-citations">
      <li :for={scenario <- @citing}>
        <.link patch={@scenario_path.(scenario)} class="foundations-citation-link">
          {scenario.title}
        </.link>
      </li>
    </ul>
    <p :if={@citing == []} class="foundations-citations-empty">No Scenario uses this job yet.</p>
    """
  end

  defp scenario_count_label([_single]), do: "Scenario"
  defp scenario_count_label(_many), do: "Scenarios"

  defp entries(canon, kind) do
    canon.entries
    |> Enum.filter(&(&1.kind == kind))
    |> Enum.sort_by(& &1.id)
  end

  defp color_tokens(tokens) do
    tokens
    |> Map.values()
    |> Enum.filter(&(&1.type == "color"))
    |> Enum.reject(&String.starts_with?(&1.path, "color.contrast-pairs."))
    |> Enum.sort_by(fn token ->
      {Enum.find_index(@color_order, &(&1 == token.path)), token.path}
    end)
  end

  defp color_groups(tokens) do
    colors = color_tokens(tokens)

    Enum.flat_map(@color_groups, fn {prefix, label} ->
      entries = Enum.filter(colors, &String.starts_with?(&1.path, prefix))
      if entries == [], do: [], else: [{label, entries, prefix}]
    end)
  end

  defp color_name(path, prefix) do
    path
    |> String.replace_prefix(prefix, "")
    |> String.replace(".", " · ")
    |> humanize()
  end

  defp color_hex(%{value: %{hex: hex}}), do: hex
  defp color_hex(%{resolved: %{hex: hex}}), do: hex
  defp color_hex(_token), do: "#000000"

  defp color_hex_at(tokens, path) do
    case Map.fetch(tokens, path) do
      {:ok, token} -> color_hex(token)
      :error -> "#000000"
    end
  end

  defp specimens(tokens) do
    tokens
    |> Map.values()
    |> Enum.filter(&(&1.type == "typography"))
    |> Enum.sort_by(fn token ->
      order = ~w(display heading body dense-text label ids-and-codes)
      {Enum.find_index(order, &("typography." <> &1 == token.path)), token.path}
    end)
    |> Enum.map(&specimen/1)
  end

  defp specimen(token) do
    value = typography_value(token)
    family = family_string(value["fontFamily"])
    size = dimension(value["fontSize"])
    weight = format_number(value["fontWeight"])
    tracking = tracking(value["letterSpacing"])

    %{
      path: token.path,
      key: token.path |> String.replace_prefix("typography.", "") |> humanize(),
      family: family,
      size: size,
      weight: weight,
      tracking: tracking,
      sample: Map.get(@specimen_samples, token.path, token.path),
      values: "#{size} · #{weight_name(weight)}"
    }
  end

  defp typography_value(%{value: value}) when is_map(value), do: value
  defp typography_value(%{resolved: value}) when is_map(value), do: value
  defp typography_value(_token), do: %{}

  defp family_string(family) when is_binary(family), do: family
  defp family_string(family) when is_list(family), do: Enum.join(family, ", ")
  defp family_string(_family), do: ""

  defp dimension(%{"value" => value, "unit" => unit}), do: "#{format_number(value)}#{unit}"
  defp dimension(_value), do: ""

  defp weight_name("400"), do: "Regular"
  defp weight_name("600"), do: "Semibold"
  defp weight_name("700"), do: "Bold"
  defp weight_name(value), do: value

  defp tracking(%{"value" => 0}), do: "0"
  defp tracking(nil), do: "0"
  defp tracking(value), do: dimension(value)

  defp format_number(value) when is_integer(value), do: Integer.to_string(value)
  defp format_number(value) when is_float(value), do: Float.to_string(value)
  defp format_number(value), do: to_string(value)

  defp font_line(tokens) do
    case {font_family(tokens, "font.sans"), font_family(tokens, "font.mono")} do
      {"", ""} -> ""
      {sans, ""} -> "#{sans} for text."
      {"", mono} -> "#{mono} for codes."
      {sans, mono} -> "#{sans} for text; #{mono} for codes."
    end
  end

  defp font_family(tokens, path) do
    case Map.fetch(tokens, path) do
      {:ok, token} -> token.value |> family_string() |> String.split(",") |> hd() |> String.trim()
      :error -> ""
    end
  end

  defp role_rows(%{schemes: schemes}) do
    light = Map.get(schemes, "light", %{})

    Enum.flat_map(@role_order, fn {role, group} ->
      case get_in(light, [group, role]) do
        %{value: value} -> [role_row(role, group, value)]
        _ -> []
      end
    end)
  end

  defp role_rows(_scheme), do: []

  defp role_row(role, "space", value) do
    %{label: humanize(role), value: dimension(value), size: value["value"], radius: 0}
  end

  defp role_row(_role, "radius", value) do
    %{label: "Console corners", value: dimension(value), size: 24, radius: value["value"]}
  end

  defp role_row("press", "motion", value) do
    %{label: "Button press", value: dimension(value), size: nil, radius: nil}
  end

  defp role_row("enter", "motion", _value) do
    %{label: "Entrance", value: "Slows to a stop", size: nil, radius: nil}
  end

  defp glossary_groups(canon, term_icons, term_groups) do
    terms = entries(canon, "term")
    by_id = Map.new(terms, &{&1.id, &1})

    {groups, remaining} =
      Enum.map_reduce(term_groups, by_id, fn {title, ids}, available ->
        rows = for id <- Enum.uniq(ids), entry = available[id], do: entry
        {{title, rows}, Map.drop(available, ids)}
      end)

    ungrouped = Enum.filter(terms, &Map.has_key?(remaining, &1.id))

    (groups ++ [{nil, ungrouped}])
    |> Enum.reject(fn {_, rows} -> rows == [] end)
    |> Enum.map(fn {title, rows} -> {title, glossary_rows(rows, term_icons)} end)
  end

  defp glossary_rows(terms, term_icons) do
    terms
    |> Enum.map(fn entry ->
      %{
        term: humanize(entry.id),
        icon: Map.get(term_icons, entry.id),
        paragraphs: paragraphs(entry.body),
        status: entry.status
      }
    end)
  end

  attr :card, :map, required: true
  attr :scenario_path, :any, required: true

  defp job_card(assigns) do
    ~H"""
    <article
      class="foundations-card"
      data-kind="job"
      id={"canon-#{@card.entry.id}"}
      tabindex="-1"
    >
      <div class="foundations-card-header">
        <h3 class="foundations-card-title">{@card.title}</h3>
        <.status_badge :if={@card.entry.status == "confirmed"} status={@card.entry.status} />
      </div>
      <p :if={@card.section} class="foundations-card-meta">{@card.section}</p>
      <p :for={paragraph <- @card.paragraphs} class="foundations-card-body">
        {paragraph}
      </p>
      <.citations citing={@card.citing} scenario_path={@scenario_path} />
    </article>
    """
  end

  defp job_groups(persona_cards, job_cards) do
    by_id = Map.new(job_cards, &{&1.entry.id, &1})

    for persona <- persona_cards,
        job_id = persona.job && persona.job.id,
        job = job_id && Map.get(by_id, job_id),
        job != nil,
        do: %{persona: persona, job: job}
  end

  defp orphan_jobs(persona_cards, job_cards) do
    grouped = persona_cards |> job_groups(job_cards) |> MapSet.new(& &1.job.entry.id)
    Enum.reject(job_cards, &MapSet.member?(grouped, &1.entry.id))
  end

  defp humanize(id), do: id |> String.replace("-", " ") |> String.capitalize()

  defp paragraphs(body) do
    body
    |> String.split(~r/\n\s*\n/)
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
  end

  defp section_titles(canon) do
    canon.entries
    |> Enum.filter(&(&1.kind == "section"))
    |> Map.new(&{&1.id, &1.data["title"] || &1.id})
  end

  defp job_titles(canon) do
    canon.entries
    |> Enum.filter(&(&1.kind == "job"))
    |> Map.new(&{&1.id, &1.data["title"] || &1.id})
  end

  defp section_title(_titles, nil), do: nil
  defp section_title(titles, id), do: Map.get(titles, id, id)

  defp persona_cards(canon, illustrations, job_titles, section_titles) do
    canon
    |> entries("persona")
    |> Enum.map(fn entry ->
      %{
        entry: entry,
        title: entry.data["who"] || entry.id,
        section: section_title(section_titles, entry.data["section"]),
        paragraphs: paragraphs(entry.body),
        job: persona_job(entry.data["job"], job_titles),
        illustration: Map.get(illustrations, entry.id)
      }
    end)
  end

  defp persona_job(job_id, job_titles) when is_binary(job_id) do
    %{
      id: job_id,
      title: Map.get(job_titles, job_id, job_id),
      linked: Map.has_key?(job_titles, job_id)
    }
  end

  defp persona_job(_job_id, _job_titles), do: nil

  defp job_cards(canon, citations, section_titles) do
    canon
    |> entries("job")
    |> Enum.map(fn entry ->
      %{
        entry: entry,
        title: entry.data["title"] || entry.id,
        section: section_title(section_titles, entry.data["section"]),
        paragraphs: paragraphs(entry.body),
        citing: Map.get(citations, entry.id, [])
      }
    end)
  end

  defp citations_by(scenarios, kind) do
    citations =
      for scenario <- scenarios,
          citation <- scenario.citations,
          citation.kind == kind,
          do: {citation.id, scenario}

    citations
    |> Enum.reduce(%{}, fn {id, scenario}, acc ->
      Map.update(acc, id, [scenario], &[scenario | &1])
    end)
    |> Map.new(fn {id, list} -> {id, Enum.reverse(list)} end)
  end

  defp contrast_rows(canon) do
    if map_size(canon.contrast) == 0 do
      []
    else
      Enum.map(@contrast_order, fn pair ->
        light = get_in(canon.contrast, [pair, "light"]) || %{}
        dark = get_in(canon.contrast, [pair, "dark"]) || %{}
        minimum = Map.get(light, :minimum)

        %{
          pair: pair,
          minimum: minimum_label(minimum),
          light: contrast_sample(canon.tokens, pair, "light", light, minimum),
          dark: contrast_sample(canon.tokens, pair, "dark", dark, minimum)
        }
      end)
    end
  end

  defp contrast_sample(tokens, pair, scheme, entry, minimum) do
    stated = Map.get(entry, :stated)

    %{
      text: color_hex_at(tokens, "color.contrast-pairs.#{pair}.#{scheme}.text"),
      ground: color_hex_at(tokens, "color.contrast-pairs.#{pair}.#{scheme}.ground"),
      stated: stated_label(stated),
      status: contrast_status(stated, minimum)
    }
  end

  defp contrast_status(stated, minimum)
       when is_number(stated) and is_number(minimum) and stated >= minimum,
       do: "pass"

  defp contrast_status(stated, minimum) when is_number(stated) and is_number(minimum),
    do: "below minimum"

  defp contrast_status(_stated, _minimum), do: "not stated"

  defp stated_label(value) when is_float(value),
    do: :erlang.float_to_binary(value, decimals: 2) <> ":1"

  defp stated_label(value) when is_integer(value), do: "#{value}.00:1"
  defp stated_label(_value), do: ""

  defp minimum_label(4.5), do: "4.5:1"
  defp minimum_label(3.0), do: "3:1"
  defp minimum_label(value) when is_number(value), do: "#{value}:1"
  defp minimum_label(_value), do: ""
end
