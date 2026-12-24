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

  attr :sections, :list,
    default: [:tokens, :glossary, :personas, :jobs, :contrast, :provenance, :differences]

  def foundations(assigns) do
    canon = assigns.canon
    section_titles = section_titles(canon)
    job_titles = job_titles(canon)
    citations = citation_map(assigns.catalog)

    assigns =
      assigns
      |> assign(:color_groups, color_groups(canon.tokens))
      |> assign(:specimens, specimens(canon.tokens))
      |> assign(:font_line, font_line(canon.tokens))
      |> assign(:role_rows, role_rows(canon.scheme))
      |> assign(:glossary, glossary_rows(canon))
      |> assign(:persona_cards, persona_cards(canon, citations, job_titles, section_titles))
      |> assign(:job_cards, job_cards(canon, citations, section_titles))
      |> assign(
        :job_groups,
        job_groups(
          persona_cards(canon, citations, job_titles, section_titles),
          job_cards(canon, citations, section_titles)
        )
      )
      |> assign(
        :orphan_jobs,
        orphan_jobs(
          persona_cards(canon, citations, job_titles, section_titles),
          job_cards(canon, citations, section_titles)
        )
      )
      |> assign(:contrast_rows, contrast_rows(canon))
      |> assign(:provenance, canon.provenance)
      |> assign(:difference_rule, difference_rule(canon))
      |> assign(:difference_rows, difference_rows(canon))

    ~H"""
    <div class="foundations">
      <section
        :if={:tokens in @sections}
        class="foundations-section"
        aria-labelledby="foundations-tokens"
      >
        <h2 id="foundations-tokens">Tokens</h2>

        <h3 id="foundations-color" class="foundations-subheading">Color</h3>
        <p :if={@color_groups == []} class="foundations-empty">
          No color tokens are declared in this canon.
        </p>
        <div :for={{label, tokens, prefix} <- @color_groups} class="foundations-color-group">
          <p class="foundations-group-label">{label}</p>
          <ul class="foundations-swatch-grid">
            <li :for={token <- tokens} class="foundations-swatch">
              <svg class="foundations-swatch-color" aria-hidden="true">
                <rect width="100%" height="100%" rx="8" fill={color_hex(token)} />
              </svg>
              <code class="foundations-token-path">{relative_path(token.path, prefix)}</code>
              <code class="foundations-token-value">{color_hex(token)}</code>
            </li>
          </ul>
          <p :if={label == "Signal"} class="foundations-note">Orange is artwork, never a status.</p>
        </div>

        <h3 id="foundations-type" class="foundations-subheading">Type</h3>
        <p :if={@specimens == []} class="foundations-empty">
          No type tokens are declared in this canon.
        </p>
        <p :if={@specimens != []} class="foundations-font-line">{@font_line}</p>
        <ul :if={@specimens != []} class="foundations-type-list">
          <li :for={specimen <- @specimens} class="foundations-type-row">
            <p class="foundations-type-meta">
              <code class="foundations-token-path">{specimen.key}</code>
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

        <h3 class="foundations-subheading">Spacing, radius and motion</h3>
        <p :if={@role_rows == []} class="foundations-empty">
          No spacing, radius or motion roles are declared in this canon.
        </p>
        <dl :if={@role_rows != []} class="foundations-role-list">
          <div :for={row <- @role_rows} class="foundations-role-row">
            <dt>{row.role}</dt>
            <dd>
              <code class="foundations-token-path">{row.path}</code>
              <span>{row.value}</span>
            </dd>
          </div>
        </dl>
      </section>

      <section
        :if={:glossary in @sections}
        class="foundations-section"
        aria-labelledby="foundations-glossary"
      >
        <h2 id="foundations-glossary">Glossary</h2>
        <p :if={@glossary == []} class="foundations-empty">
          No terms are declared in this canon.
        </p>
        <div :if={@glossary != []}>
          <p class="foundations-intro">
            The words this product uses, in the product's own language.
          </p>
          <dl class="foundations-glossary-list">
            <div :for={row <- @glossary} class="foundations-glossary-row">
              <dt class="foundations-glossary-term">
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
        aria-labelledby="foundations-personas"
      >
        <h2 id="foundations-personas">Personas</h2>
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
              <div class="foundations-card-header">
                <h3 class="foundations-card-title">{card.title}</h3>
                <.status_badge :if={card.entry.status == "confirmed"} status={card.entry.status} />
              </div>
              <p :if={card.section} class="foundations-card-meta">{card.section}</p>
              <p :for={paragraph <- card.paragraphs} class="foundations-card-body">
                {paragraph}
              </p>
              <.citations
                kind="persona"
                citing={card.citing}
                scenario_path={@scenario_path}
                list={false}
              />
            </article>
          </li>
        </ul>
      </section>

      <section
        :if={:jobs in @sections}
        class="foundations-section"
        aria-labelledby="foundations-jobs"
      >
        <h2 id="foundations-jobs">Jobs to be done</h2>
        <p :if={@job_cards == []} class="foundations-empty">
          No jobs are declared in this canon.
        </p>
        <div :for={group <- @job_groups} class="foundations-job-group">
          <h3 class="foundations-job-persona">{group.persona.title}</h3>
          <.job_card card={group.job} scenario_path={@scenario_path} />
        </div>
        <div :if={@orphan_jobs != []} class="foundations-job-group">
          <h3 class="foundations-job-persona">Not tied to a persona</h3>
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
          <p class="foundations-intro">
            Declared pairs and their ratios, checked on every build.
          </p>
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
                    <code>{sample.text}</code> on <code>{sample.ground}</code>
                    <span>{sample.stated}</span>
                  </p>
                  <.status_badge :if={sample.status != "pass"} status={sample.status} />
                </div>
              </div>
            </li>
          </ul>
        </div>
      </section>

      <section
        :if={:provenance in @sections}
        class="foundations-section"
        aria-labelledby="foundations-provenance"
      >
        <h2 id="foundations-provenance">Provenance</h2>
        <dl class="foundations-provenance">
          <dt>Repository</dt>
          <dd><code>{@provenance["source"]["repository"]}</code></dd>
          <dt>Tag</dt>
          <dd>{@provenance["source"]["tag"]}</dd>
          <dt>Commit</dt>
          <dd><code>{@provenance["source"]["commit"]}</code></dd>
          <dt>Files checked</dt>
          <dd>{length(@provenance["files"])}</dd>
          <dt>Provenance entries</dt>
          <dd>{length(@provenance["entries"])}</dd>
        </dl>
        <p :for={notice <- @provenance["notices"]} class="foundations-notice">{notice}</p>
      </section>

      <section
        :if={:differences in @sections}
        class="foundations-section"
        aria-labelledby="foundations-differences"
      >
        <div class="foundations-heading-row">
          <h2 id="foundations-differences">Known source differences</h2>
          <.status_badge
            :if={@difference_rule && @difference_rule.status == "confirmed"}
            status={@difference_rule.status}
          />
        </div>
        <p :if={@difference_rule == nil} class="foundations-empty">
          No known source differences are declared.
        </p>
        <div :if={@difference_rule} class="foundations-differences">
          <p class="foundations-intro">{@difference_rule.body}</p>
          <ol class="foundations-difference-list">
            <li :for={row <- @difference_rows} class="foundations-difference-row">
              <h3 class="foundations-difference-number">Difference {row["number"]}</h3>
              <dl class="foundations-difference-facts">
                <div>
                  <dt>Source</dt>
                  <dd>{row["source"]}</dd>
                </div>
                <div>
                  <dt>Contract</dt>
                  <dd>{row["contract"]}</dd>
                </div>
                <div>
                  <dt>Why</dt>
                  <dd>{row["why"]}</dd>
                </div>
              </dl>
            </li>
          </ol>
        </div>
      </section>
    </div>
    """
  end

  attr :status, :string, required: true

  defp status_badge(assigns) do
    ~H"""
    <span class="foundations-status" data-status={@status}>{@status}</span>
    """
  end

  attr :kind, :string, required: true
  attr :citing, :list, required: true
  attr :scenario_path, :any, required: true
  attr :list, :boolean, default: true

  defp citations(assigns) do
    assigns =
      assigns
      |> assign(:empty_label, citations_empty(assigns.kind))
      |> assign(
        :heading,
        "Appears in #{length(assigns.citing)} #{scenario_count_label(assigns.citing)}"
      )

    ~H"""
    <h4 :if={@citing != []} class="foundations-citations-heading">{@heading}</h4>
    <ul :if={@citing != [] && @list} class="foundations-citations">
      <li :for={scenario <- @citing}>
        <.link patch={@scenario_path.(scenario)} class="foundations-citation-link">
          {scenario.title}
        </.link>
      </li>
    </ul>
    <p :if={@citing == []} class="foundations-citations-empty">{@empty_label}</p>
    """
  end

  defp scenario_count_label([_single]), do: "Scenario"
  defp scenario_count_label(_many), do: "Scenarios"

  defp citations_empty("persona"), do: "No Scenario uses this persona yet."
  defp citations_empty("job"), do: "No Scenario uses this job yet."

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
    |> Enum.sort_by(& &1.path)
  end

  defp color_groups(tokens) do
    colors = color_tokens(tokens)

    Enum.flat_map(@color_groups, fn {prefix, label} ->
      entries = Enum.filter(colors, &String.starts_with?(&1.path, prefix))
      if entries == [], do: [], else: [{label, entries, prefix}]
    end)
  end

  defp relative_path(path, prefix), do: String.replace_prefix(path, prefix, "")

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
    |> Enum.sort_by(& &1.path)
    |> Enum.map(&specimen/1)
  end

  defp specimen(token) do
    value = typography_value(token)
    family = family_string(value["fontFamily"])
    size = dimension(value["fontSize"])
    weight = format_number(value["fontWeight"])
    line_height = line_height(value["lineHeight"])
    tracking = tracking(value["letterSpacing"])

    %{
      path: token.path,
      key: token.path |> Path.basename(),
      family: family,
      size: size,
      weight: weight,
      tracking: tracking,
      sample: Map.get(@specimen_samples, token.path, token.path),
      values: Enum.join([size, weight, line_height, tracking], " · ")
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

  defp line_height(value) when is_number(value), do: format_number(value)
  defp line_height(value), do: dimension(value)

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
        %{path: path, value: value} -> [%{role: role, path: path, value: role_value(value)}]
        _ -> []
      end
    end)
  end

  defp role_rows(_scheme), do: []

  defp role_value(%{"value" => value, "unit" => unit}), do: "#{format_number(value)}#{unit}"

  defp role_value(value) when is_list(value),
    do: "cubic-bezier(#{Enum.map_join(value, ", ", &format_number/1)})"

  defp role_value(value), do: to_string(value)

  defp glossary_rows(canon) do
    canon
    |> entries("term")
    |> Enum.map(fn entry ->
      %{
        term: humanize(entry.id),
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
        <h4 class="foundations-card-title">{@card.title}</h4>
        <.status_badge :if={@card.entry.status == "confirmed"} status={@card.entry.status} />
      </div>
      <p :if={@card.section} class="foundations-card-meta">{@card.section}</p>
      <p :for={paragraph <- @card.paragraphs} class="foundations-card-body">
        {paragraph}
      </p>
      <.citations kind="job" citing={@card.citing} scenario_path={@scenario_path} />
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

  defp persona_cards(canon, citations, job_titles, section_titles) do
    canon
    |> entries("persona")
    |> Enum.map(fn entry ->
      %{
        entry: entry,
        title: entry.data["who"] || entry.id,
        section: section_title(section_titles, entry.data["section"]),
        paragraphs: paragraphs(entry.body),
        job: persona_job(entry.data["job"], job_titles),
        citing: Map.get(citations.persona, entry.id, [])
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
        citing: Map.get(citations.job, entry.id, [])
      }
    end)
  end

  defp citation_map(catalog) do
    scenarios = Enum.flat_map(catalog.stories, & &1.scenarios)

    %{
      persona: citations_by(scenarios, :persona),
      job: citations_by(scenarios, :job)
    }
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

  defp difference_rule(canon) do
    Enum.find(canon.entries, &(&1.kind == "rule" and &1.id == "known-source-differences"))
  end

  defp difference_rows(canon) do
    case difference_rule(canon) do
      nil -> []
      rule -> rule.data["differences"] |> List.wrap() |> Enum.sort_by(& &1["number"])
    end
  end
end
