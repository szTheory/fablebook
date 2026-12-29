defmodule OperatorHost.Book.ScenarioControlsComponent do
  use Phoenix.Component

  attr(:enabled, :boolean, required: true)
  attr(:attempts, :integer, required: true)
  attr(:ratio, :float, required: true)
  attr(:title, :string, required: true)
  attr(:state, :string, required: true)
  attr(:settings, :map, required: true)

  def render(assigns) do
    ~H"""
    <article data-controls-demo>
      <h2>{@title}</h2>
      <p id="controls-demo-enabled">Enabled: {@enabled}</p>
      <p id="controls-demo-attempts">Attempts: {@attempts}</p>
      <p id="controls-demo-ratio">Ratio: {@ratio}</p>
      <p id="controls-demo-state">State: {@state}</p>
      <p id="controls-demo-gap">Gap: {@settings.gap}</p>
    </article>
    """
  end
end

defmodule OperatorHost.Book.ScenarioControls do
  use Fablebook.Story,
    subject: &OperatorHost.Book.ScenarioControlsComponent.render/1,
    tier: :screen,
    controls: %{
      enabled: %{label: "Enabled", type: :boolean},
      attempts: %{label: "Attempts", type: :integer},
      ratio: %{label: "Ratio", type: :float},
      title: %{label: "Title", type: :string},
      state: %{label: "State", type: :select, values: ["Ready", "Paused"]},
      settings: %{
        label: "Settings",
        type: :preset,
        presets: %{compact: %{gap: 4}, spacious: %{gap: 8}}
      }
    },
    waiver: %{
      reason: "A controls fixture, not product content.",
      states: [:loading, :error, :empty]
    }

  @scenario title: "Controls demonstration",
            desc: "A compiled Scenario with every approved control type.",
            waiver: %{reason: "A controls fixture, not product content."}
  def primary do
    %{
      attrs: %{
        enabled: true,
        attempts: 3,
        ratio: 0.5,
        title: "Controls demonstration",
        state: "Ready",
        settings: %{gap: 4}
      }
    }
  end
end

defmodule OperatorHost.Book.ScenarioEmptyControlsComponent do
  use Phoenix.Component

  attr(:note, :string, default: nil)

  def render(assigns) do
    ~H"""
    <p id="empty-controls-demo">A compiled Scenario with no editable attrs.</p>
    """
  end
end

defmodule OperatorHost.Book.ScenarioEmptyControls do
  use Fablebook.Story,
    subject: &OperatorHost.Book.ScenarioEmptyControlsComponent.render/1,
    tier: :screen,
    waiver: %{
      reason: "A controls fixture, not product content.",
      states: [:loading, :error, :empty]
    }

  @scenario title: "No editable attrs",
            desc: "This Scenario has no declared controls.",
            waiver: %{reason: "A controls fixture, not product content."}
  def primary, do: %{attrs: %{}}
end
