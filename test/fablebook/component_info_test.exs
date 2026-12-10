defmodule Fablebook.ComponentInfoTest.Components do
  use Phoenix.Component

  attr :zebra, :string, doc: "The later alphabetic attribute."
  attr :alpha, :string, doc: "The earlier alphabetic attribute."

  slot :zebra_slot, doc: "The later alphabetic slot." do
    attr :zebra_value, :string, doc: "The later slot attribute."
    attr :alpha_value, :string, doc: "The earlier slot attribute."
  end

  slot :alpha_slot, doc: "The earlier alphabetic slot."

  def panel(assigns) do
    ~H"""
    <div>
      {@zebra}
      {@alpha}
      {render_slot(@zebra_slot)}
      {render_slot(@alpha_slot)}
    </div>
    """
  end
end

defmodule Fablebook.ComponentInfoTest.EmptyMetadata do
  def panel(assigns), do: assigns
  def __components__, do: %{panel: %{kind: :def, attrs: [], slots: [], line: 1}}
end

defmodule Fablebook.ComponentInfoTest.MissingMetadata do
  def panel(assigns), do: assigns
  def __components__, do: %{}
end

defmodule Fablebook.ComponentInfoTest.Candidates do
  use Phoenix.Component

  attr :false_default, :boolean, default: false
  attr :nil_default, :string, default: nil
  attr :example_pick, :string, examples: ["Declared example", "Second example"]
  attr :value_pick, :string, values: ["Declared value", "Second value"]
  attr :no_candidate, :string

  def choices(assigns) do
    ~H"""
    <div>
      {@false_default}
      {@nil_default}
      {@example_pick}
      {@value_pick}
      {@no_candidate}
    </div>
    """
  end
end

defmodule Fablebook.ComponentInfoTest do
  use ExUnit.Case, async: true

  alias Fablebook.ComponentInfo
  alias Fablebook.ComponentInfoTest.Candidates
  alias Fablebook.ComponentInfoTest.Components

  test "reads real declarations in source order with stable line tie-breaks" do
    assert {:ok, %{status: :present, attrs: attrs, slots: slots}} =
             ComponentInfo.fetch(Components, :panel)

    assert Enum.map(attrs, & &1.name) == [:zebra, :alpha]
    assert Enum.map(slots, & &1.name) == [:zebra_slot, :alpha_slot]
    assert Enum.map(hd(slots).attrs, & &1.name) == [:zebra_value, :alpha_value]

    assert Enum.all?(attrs ++ Enum.flat_map(slots, & &1.attrs), fn attr ->
             is_integer(attr.line) and is_list(attr.opts)
           end)
  end

  test "keeps a valid empty declaration distinct from absent metadata" do
    assert {:ok, %{status: :present, attrs: [], slots: []}} =
             ComponentInfo.fetch(Fablebook.ComponentInfoTest.EmptyMetadata, :panel)

    assert {:ok, :missing} =
             ComponentInfo.fetch(Fablebook.ComponentInfoTest.MissingMetadata, :panel)
  end

  test "tags reader exceptions and malformed reflection data without leaking terms" do
    raising_reader = fn _module -> raise "private reader detail" end
    malformed_reader = fn _module -> %{panel: %{kind: :def, attrs: :bad, slots: [], line: 1}} end

    malformed_type_reader = fn _module ->
      %{
        panel: %{
          kind: :def,
          attrs: [%{name: :label, type: %{}, required: false, doc: nil, opts: [], line: 1}],
          slots: [],
          line: 1
        }
      }
    end

    assert {:error, :reflection_failed} =
             ComponentInfo.fetch(Components, :panel, raising_reader)

    assert {:error, :incompatible_reflection} =
             ComponentInfo.fetch(Components, :panel, malformed_reader)

    assert {:error, :incompatible_reflection} =
             ComponentInfo.fetch(Components, :panel, malformed_type_reader)

    assert {:error, :incompatible_reflection} =
             ComponentInfo.fetch(Components, :panel, fn _ -> nil end)
  end

  test "rejects non-component identities before invoking the reader" do
    reader = fn _module -> flunk("reader must not run for an invalid identity") end

    assert {:error, :invalid_component} =
             ComponentInfo.fetch(Components, :not_a_component, reader)

    assert {:error, :invalid_component} = ComponentInfo.fetch(String, :length, reader)
  end

  test "candidate selection uses only present declarations and preserves false and nil" do
    assert {:ok, %{status: :present, attrs: attrs}} = ComponentInfo.fetch(Candidates, :choices)
    by_name = Map.new(attrs, &{&1.name, &1})

    assert ComponentInfo.candidate(by_name.false_default) ==
             {:declared, %{source: :default, value: false}}

    assert ComponentInfo.candidate(by_name.nil_default) ==
             {:declared, %{source: :default, value: nil}}

    assert ComponentInfo.candidate(by_name.example_pick) ==
             {:declared, %{source: :examples, value: "Declared example"}}

    assert ComponentInfo.candidate(by_name.value_pick) ==
             {:declared, %{source: :values, value: "Declared value"}}

    assert ComponentInfo.candidate(by_name.no_candidate) == :none

    assert ComponentInfo.candidate(%{opts: [examples: [nil]]}) ==
             {:declared, %{source: :examples, value: nil}}

    assert ComponentInfo.candidate(%{opts: [default: nil, examples: ["Ignored"]]}) ==
             {:declared, %{source: :default, value: nil}}

    assert ComponentInfo.candidate(%{opts: [default: false, examples: ["Ignored"]]}) ==
             {:declared, %{source: :default, value: false}}

    assert ComponentInfo.candidate(%{opts: [examples: [], values: [:first]]}) ==
             {:declared, %{source: :values, value: :first}}

    assert ComponentInfo.candidate(%{opts: [examples: [], values: []]}) == :none
    assert ComponentInfo.candidate(%{opts: [:not_a_keyword]}) == :none
  end

  test "identifies the selected lock and the actual loaded framework versions" do
    lockfile = Mix.Project.config()[:lockfile] || "mix.lock"
    phoenix = app_version(:phoenix)
    live_view = app_version(:phoenix_live_view)
    expected_canary_sha = System.get_env("FABLEBOOK_COMPONENT_INFO_CANARY_SHA")

    if expected_canary_sha do
      generator = System.get_env("FABLEBOOK_COMPONENT_INFO_GENERATOR")

      assert Path.basename(lockfile) == "mix.lock"
      assert Version.compare(phoenix, "1.8.17") in [:eq, :gt]
      assert Version.compare(live_view, "1.2.9") in [:eq, :gt]

      assert is_binary(generator) and
               Regex.match?(~r/^\d+\.\d+\.\d+([+-][A-Za-z0-9.-]+)?$/, generator)

      assert System.get_env("GH_TOKEN") == nil
      assert System.get_env("GITHUB_TOKEN") == nil
      assert System.get_env("GITHUB_OUTPUT") == nil
      assert System.get_env("GITHUB_ENV") == nil

      deps = Mix.Project.deps_paths()
      live_view_path = Path.expand(Map.fetch!(deps, :phoenix_live_view))
      loaded_component = :code.which(Phoenix.Component) |> to_string() |> Path.expand()
      live_view_app_path = Application.app_dir(:phoenix_live_view) |> Path.expand()

      assert Path.dirname(loaded_component) == Path.join(live_view_app_path, "ebin")

      {actual_sha, 0} =
        System.cmd("git", ["-C", live_view_path, "rev-parse", "HEAD"], stderr_to_stdout: true)

      assert String.trim(actual_sha) == expected_canary_sha
    else
      if System.get_env("FABLEBOOK_FLOOR") == "1" do
        assert phoenix == "1.8.17"
        assert Path.basename(lockfile) == "mix.floor.lock"
        assert live_view == "1.2.9"
      else
        assert phoenix == "1.8.18"
        assert Path.basename(lockfile) == "mix.lock"
        assert live_view == "1.2.16"
      end
    end
  end

  test "reflection failures receive only the matching Book-owned fallback" do
    reader = fn _module -> raise "private reflection detail" end
    key = {Components, :panel}

    fallback = %{
      controls: [
        %{name: :tone, label: "Status badge tone", type: :select, values: ["Neutral", "Warning"]}
      ]
    }

    assert {:ok,
            %{status: :reflection_failed_with_fallback, component: ^key, fallback: normalized}} =
             ComponentInfo.resolve(Components, :panel, %{key => fallback}, reader)

    assert normalized.controls == [
             %{
               name: :tone,
               label: "Status badge tone",
               type: :select,
               values: ["Neutral", "Warning"]
             }
           ]

    assert {:ok, %{status: :reflection_failed_without_fallback, fallback: nil}} =
             ComponentInfo.resolve(
               Components,
               :panel,
               %{{Fablebook.ComponentInfoTest.MissingMetadata, :panel} => fallback},
               reader
             )

    assert {:ok, %{status: :normal, fallback: nil}} =
             ComponentInfo.resolve(Components, :panel, %{key => fallback})
  end

  test "fallback declarations are bounded and empty candidates mean no input" do
    reader = fn _module -> raise "reflection unavailable" end
    key = {Components, :panel}

    empty = %{controls: [%{name: :tone, label: "Tone", type: :select, values: []}]}

    assert {:ok,
            %{status: :reflection_failed_with_fallback, fallback: %{controls: [%{values: []}]}}} =
             ComponentInfo.resolve(Components, :panel, %{key => empty}, reader)

    for invalid <- [
          %{controls: [%{name: :tone, label: " ", type: :select, values: ["A"]}]},
          %{controls: [%{name: :tone, label: "Tone", type: :text, values: ["A"]}]},
          %{controls: [%{name: :tone, label: "Tone", type: :select, values: ["A", "A"]}]},
          %{
            controls: [
              %{name: :tone, label: "Tone", type: :select, values: [String.duplicate("x", 121)]}
            ]
          },
          %{controls: [%{name: :tone, label: "Tone", type: :select, values: [], extra: true}]},
          %{
            controls: [
              Map.fetch!(empty, :controls) |> hd(),
              Map.fetch!(empty, :controls) |> hd()
            ]
          }
        ] do
      assert {:error, :invalid_fallback} =
               ComponentInfo.resolve(Components, :panel, %{key => invalid}, reader)
    end
  end

  defp app_version(app) do
    app
    |> Application.spec(:vsn)
    |> to_string()
  end
end
