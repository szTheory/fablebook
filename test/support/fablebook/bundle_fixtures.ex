defmodule Fablebook.BundleFixtures.Badge do
  @moduledoc false

  use Phoenix.Component

  @doc "Renders a labelled badge for a Scenario."
  attr :label, :string, required: true, doc: "Visible badge text."
  slot :inner_block, doc: "Optional badge detail."

  def badge(assigns) do
    ~H"""
    <span class="badge" data-kind="status">{@label}{render_slot(@inner_block)}</span>
    """
  end
end

defmodule Fablebook.BundleFixtures.Redaction do
  @moduledoc false

  alias Fablebook.Bundle.Redact

  def redact(value, %{kind: _kind}),
    do: String.replace(value, "zorblax", Redact.custom_marker())

  def explode(_value, _meta), do: raise("hook failure")
end

defmodule Fablebook.BundleFixtures.RootBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "bundle_fixture",
      title: "Bundle fixture",
      description: "A Book with one Story for bundle tests.",
      path: "/admin/dev/fablebook",
      otp_app: :fablebook,
      namespace: __MODULE__,
      story_modules: :discover
    }
  end
end

defmodule Fablebook.BundleFixtures.RootBook.Journeys.Badge do
  @moduledoc false
  alias Fablebook.BundleFixtures.Badge

  use Fablebook.Story,
    subject: &Badge.badge/1,
    tier: :primitive

  @scenario title: "Ready badge",
            desc: "A badge in its ready state.",
            persona: "reviewer-v1",
            job: "JOB-01"
  def ready, do: %{attrs: %{label: "Ready"}}

  @scenario title: "Quiet badge", desc: "A badge without citations."
  def quiet, do: %{attrs: %{label: "Quiet"}}
end

defmodule Fablebook.BundleFixtures.HookedBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "bundle_fixture_hooked",
      title: "Bundle fixture with a redaction hook",
      description: "A Book that declares a redact hook.",
      path: "/admin/dev/fablebook",
      otp_app: :fablebook,
      namespace: __MODULE__,
      story_modules: :discover,
      bundle: [redact: {Fablebook.BundleFixtures.Redaction, :redact}]
    }
  end
end

defmodule Fablebook.BundleFixtures.HookedBook.Badge do
  @moduledoc false
  alias Fablebook.BundleFixtures.Badge

  use Fablebook.Story,
    subject: &Badge.badge/1,
    tier: :primitive

  @scenario title: "Marked badge", desc: "The marker word zorblax appears in this description."
  def marked, do: %{attrs: %{label: "Marked"}}
end

defmodule Fablebook.BundleFixtures.FailingHookBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "bundle_fixture_failing_hook",
      title: "Bundle fixture with a failing hook",
      description: "A Book whose redact hook raises.",
      path: "/admin/dev/fablebook",
      otp_app: :fablebook,
      namespace: __MODULE__,
      story_modules: :discover,
      bundle: [redact: {Fablebook.BundleFixtures.Redaction, :explode}]
    }
  end
end

defmodule Fablebook.BundleFixtures.FailingHookBook.Badge do
  @moduledoc false
  alias Fablebook.BundleFixtures.Badge

  use Fablebook.Story,
    subject: &Badge.badge/1,
    tier: :primitive

  @scenario title: "Failing badge", desc: "A badge built under a failing hook."
  def failing, do: %{attrs: %{label: "Failing"}}
end
