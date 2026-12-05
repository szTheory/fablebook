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
      bundle: [
        module: Fablebook.BundleFixtures.ConfiguredRoot,
        redact: {Fablebook.BundleFixtures.Redaction, :explode}
      ]
    }
  end
end

defmodule Fablebook.BundleFixtures.ConfiguredRoot do
  @moduledoc false

  def root, do: Application.get_env(:fablebook, :bundle_fixture_root, File.cwd!())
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

defmodule Fablebook.BundleFixtures.Tilde do
  @moduledoc false

  def redact(value, %{key: key}) when key == :text_node or is_binary(key), do: value <> "~"
  def redact(value, _meta), do: value
end

defmodule Fablebook.BundleFixtures.LeakyHook do
  @moduledoc false

  def redact(value, %{kind: :citation}),
    do: value <> Application.fetch_env!(:fablebook, :bundle_leak)

  def redact(value, _meta), do: value
end

defmodule Fablebook.BundleFixtures.Bare do
  @moduledoc false

  use Phoenix.Component

  def bare(assigns), do: ~H"<p>bare</p>"
end

defmodule Fablebook.BundleFixtures.Undocumented do
  @moduledoc false

  use Phoenix.Component

  attr :value, :string, required: true
  def undocumented(assigns), do: ~H"<p>{@value}</p>"
end

defmodule Fablebook.BundleFixtures.Echo do
  @moduledoc false

  use Phoenix.Component

  alias Fablebook.Test.SecretSamples

  @env_name "FABLEBOOK_BUNDLE_FIXTURE_SECRET"
  @samples Enum.map(SecretSamples.rules(), fn rule ->
             [{text, secret}] =
               rule |> SecretSamples.sample() |> StreamData.resize(20) |> Enum.take(1)

             {rule, text, secret}
           end)
  @sample_doc @samples
              |> Enum.with_index(1)
              |> Enum.map_join(" ", fn {{_rule, text, _secret}, index} ->
                "Sample #{index}: #{text}."
              end)

  def env_name, do: @env_name
  def samples, do: @samples

  @doc "Echoes text into the page. #{@sample_doc}"
  attr :text, :string, required: true, doc: "Visible text. #{@sample_doc}"
  attr :title, :string, default: "plain", doc: "Tooltip text. #{@sample_doc}"

  def echo(assigns) do
    assigns = Map.put(assigns, :env, System.get_env(@env_name))

    ~H"""
    <p title={@title}>{@text}<span :if={@env} title={@env}>{@env}</span></p>
    """
  end
end

defmodule Fablebook.BundleFixtures.SecretsBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "bundle_fixture_secrets",
      title: "Bundle fixture with secret-bearing docs",
      description: "A Book whose component docs and render output carry synthetic secrets.",
      path: "/admin/dev/fablebook",
      otp_app: :fablebook,
      namespace: __MODULE__,
      story_modules: :discover
    }
  end
end

defmodule Fablebook.BundleFixtures.SecretsBook.Card do
  @moduledoc false
  alias Fablebook.BundleFixtures.Echo

  use Fablebook.Story,
    subject: &Echo.echo/1,
    tier: :primitive

  @scenario title: "Echo card", desc: "Echoes the configured text and tooltip."
  def echo do
    %{
      attrs: %{
        text: Application.get_env(:fablebook, :bundle_echo_text, "plain text"),
        title: Application.get_env(:fablebook, :bundle_echo_title, "plain title")
      }
    }
  end
end

defmodule Fablebook.BundleFixtures.Hostile do
  @moduledoc false

  use Phoenix.Component

  def hang(assigns) do
    Process.sleep(:infinity)
    ~H"<p>never</p>"
  end

  def explode(_assigns), do: raise("hostile subject")
end

defmodule Fablebook.BundleFixtures.HangStory do
  @moduledoc false
  alias Fablebook.BundleFixtures.Hostile

  use Fablebook.Story,
    subject: &Hostile.hang/1,
    tier: :primitive

  @scenario title: "Hang", desc: "A subject that never returns."
  def hang, do: %{attrs: %{}}
end

defmodule Fablebook.BundleFixtures.ExplodeStory do
  @moduledoc false
  alias Fablebook.BundleFixtures.Hostile

  use Fablebook.Story,
    subject: &Hostile.explode/1,
    tier: :primitive

  @scenario title: "Explode", desc: "A subject that raises."
  def explode, do: %{attrs: %{}}
end

defmodule Fablebook.BundleFixtures.MarkerProbe do
  @moduledoc false

  def redact(value, _meta), do: String.replace(value, "[redacted:token]", "REVEALED")
end

defmodule Fablebook.BundleFixtures.SharedBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "bundle_fixture_shared",
      title: "Bundle fixture with a shared Scenario id",
      description: "A Book whose two Stories each have a Scenario called ready.",
      path: "/admin/dev/fablebook",
      otp_app: :fablebook,
      namespace: __MODULE__,
      story_modules: :discover
    }
  end
end

defmodule Fablebook.BundleFixtures.SharedBook.Alpha.Badge do
  @moduledoc false
  alias Fablebook.BundleFixtures.Badge

  use Fablebook.Story,
    subject: &Badge.badge/1,
    tier: :primitive

  @scenario title: "Alpha ready", desc: "The alpha badge in its ready state."
  def ready, do: %{attrs: %{label: "Alpha"}}
end

defmodule Fablebook.BundleFixtures.SharedBook.Beta.Badge do
  @moduledoc false
  alias Fablebook.BundleFixtures.Badge

  use Fablebook.Story,
    subject: &Badge.badge/1,
    tier: :primitive

  @scenario title: "Beta ready", desc: "The beta badge in its ready state."
  def ready, do: %{attrs: %{label: "Beta"}}
end

defmodule Fablebook.BundleFixtures.OrderForm do
  @moduledoc false

  use Phoenix.Component

  def order_form(assigns) do
    ~H"""
    <form action="javascript:qzaction" method="post">
      <input type="hidden" name="_csrf_token" value="qzcsrfsecret" />
      <details open><summary>Note</summary><textarea name="note" rows="2">Leave at door</textarea></details>
      <time datetime="2026-12-05">5 December</time>
    </form>
    """
  end
end

defmodule Fablebook.BundleFixtures.FormsBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "bundle_fixture_forms",
      title: "Bundle fixture with form markup",
      description: "A Book whose Scenarios render form and media markup.",
      path: "/admin/dev/fablebook",
      otp_app: :fablebook,
      namespace: __MODULE__,
      story_modules: :discover
    }
  end
end

defmodule Fablebook.BundleFixtures.FormsBook.OrderForm do
  @moduledoc false
  alias Fablebook.BundleFixtures.OrderForm

  use Fablebook.Story,
    subject: &OrderForm.order_form/1,
    tier: :primitive

  @scenario title: "Order form", desc: "An order form with a hidden token."
  def filled, do: %{attrs: %{}}
end

defmodule Fablebook.BundleFixtures.Clip do
  @moduledoc false

  use Phoenix.Component

  def clip(assigns) do
    ~H"""
    <figure><video src="/qzsource.mp4" title="qzattribute">qzfallback</video></figure>
    """
  end
end

defmodule Fablebook.BundleFixtures.FormsBook.Clip do
  @moduledoc false
  alias Fablebook.BundleFixtures.Clip

  use Fablebook.Story,
    subject: &Clip.clip/1,
    tier: :primitive

  @scenario title: "Video clip", desc: "A clip whose video tag is outside the allowlist."
  def playing, do: %{attrs: %{}}
end
