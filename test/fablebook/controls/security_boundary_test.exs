defmodule Fablebook.Controls.SecurityBoundaryTest do
  use ExUnit.Case, async: false
  use ExUnitProperties

  import Phoenix.Component, only: [assign: 3]
  import StreamData

  alias Fablebook.BookLive
  alias Fablebook.Controls.Cast
  alias Fablebook.Controls.SecurityBoundaryTest.Book
  alias Fablebook.Error
  alias Fablebook.URLState
  alias Phoenix.HTML.Safe

  setup_all do
    socket = base_socket()

    # Warm success and failure branches before taking any global atom-count sample.
    {:noreply, _socket} =
      BookLive.handle_event("scenario_control", %{"name" => "title", "value" => "warm"}, socket)

    {:noreply, _socket} =
      BookLive.handle_event("scenario_control", %{"name" => <<255>>, "value" => <<255>>}, socket)

    for payload <- ["%", "title=first&title=second", String.duplicate("x", 2_100)] do
      {:noreply, _socket} =
        BookLive.handle_params(base_params(), override_uri(payload), socket)
    end

    :ok
  end

  property "arbitrary URL override bytes cannot crash or allocate atoms" do
    check all(
            payload <- url_payloads(),
            key <- binary(max_length: 64),
            extra <- binary(max_length: 128),
            max_runs: 120
          ) do
      uri = override_uri(payload)
      params = Map.merge(%{key => extra}, base_params())
      initial_socket = base_socket()
      before_atoms = atom_count()

      {:noreply, socket} = BookLive.handle_params(params, uri, initial_socket)

      assert atom_count() == before_atoms
      assert socket.assigns.selected_entry.id == "primary"

      case socket.assigns.scenario_state_error do
        %Error{} ->
          assert socket.assigns.scenario_overrides == %{}
          assert socket.assigns.scenario_result == socket.assigns.scenario_base_result

        nil ->
          assert is_map(socket.assigns.scenario_overrides)
          assert match?({:ok, _}, socket.assigns.scenario_result)
      end
    end
  end

  property "arbitrary control names and values cannot crash or allocate atoms" do
    check all(
            name <- binary(max_length: 64),
            value <- binary(max_length: 700),
            max_runs: 120
          ) do
      initial_socket = base_socket()
      before_atoms = atom_count()

      {:noreply, socket} =
        BookLive.handle_event(
          "scenario_control",
          %{"name" => name, "value" => value},
          initial_socket
        )

      assert atom_count() == before_atoms
      assert socket.assigns.selected_entry.id == "primary"
      assert is_map(socket.assigns.scenario_overrides)
    end
  end

  test "missing, empty, malformed UTF-8, oversized, duplicate and XSS URL inputs fail closed" do
    bad_payloads = [
      :missing,
      "",
      <<"title=", 255>>,
      String.duplicate("x", 2_100),
      "title=first&title=second",
      "title=<img src=x onerror=alert(1)>"
    ]

    for payload <- bad_payloads do
      uri = override_uri(payload)
      initial_socket = base_socket()
      before_atoms = atom_count()

      {:noreply, socket} = BookLive.handle_params(base_params(), uri, initial_socket)

      assert atom_count() == before_atoms
      assert socket.assigns.selected_entry.id == "primary"

      if payload not in [:missing, "", "title=<img src=x onerror=alert(1)>"] do
        assert %Error{} = socket.assigns.scenario_state_error
        assert socket.assigns.scenario_overrides == %{}
        assert socket.assigns.scenario_result == socket.assigns.scenario_base_result
      end

      rendered =
        socket.assigns
        |> BookLive.render()
        |> Safe.to_iodata()
        |> IO.iodata_to_binary()

      refute rendered =~ "<img src=x onerror=alert(1)>"
    end
  end

  test "declarations normalize only trusted metadata and preserve every declared choice term" do
    preset_value = %{"text" => ["ready", :ready, nil, true, 7, 1.5, {"nested", %{flag: false}}]}

    controls =
      Cast.declarations(
        [
          title: [type: :string],
          mode: ["ready", "paused"],
          choice: %{type: :select, values: [true, false, nil, :ready, 7, 1.5, "safe"]},
          preset: %{
            type: :preset,
            presets:
              Map.new([{:compact, preset_value}, {String.duplicate("n", 64), preset_value}])
          },
          invalid_label: %{type: :string, label: <<255>>},
          long_label: %{type: :string, label: String.duplicate("x", 121)},
          __changed__: [type: :string]
        ],
        %{
          title: "Base",
          mode: "ready",
          choice: true,
          preset: preset_value,
          invalid_label: "Base",
          long_label: "Base",
          __changed__: "Reserved"
        }
      )

    assert Enum.map(controls, & &1.name) == [
             :choice,
             :invalid_label,
             :long_label,
             :mode,
             :preset,
             :title
           ]

    assert Enum.find(controls, &(&1.name == :choice)).options
           |> Enum.map(& &1.label) == ["True", "False", "None", "Ready", "7", "1.5", "safe"]

    assert Enum.find(controls, &(&1.name == :invalid_label)).label == "Invalid label"
    assert Enum.find(controls, &(&1.name == :long_label)).label == "Long label"

    assert Enum.find(controls, &(&1.name == :mode)).options |> Enum.map(& &1.value) == [
             "ready",
             "paused"
           ]

    assert Enum.find(controls, &(&1.name == :preset)).value == preset_value
  end

  test "declarations reject malformed containers, bases, option lists and preset names" do
    assert Cast.declarations(%{path: %{type: :string}}, %URI{path: "/not-a-map"}) == []
    assert Cast.declarations([{:title, %{type: :string}}, :malformed], %{title: "Base"}) == []

    for values <- [
          [],
          Enum.to_list(1..33),
          ["duplicate", "duplicate"],
          [<<255>>],
          [String.duplicate("x", 513)]
        ] do
      assert Cast.declarations(
               %{choice: %{type: :select, values: values}},
               %{choice: List.first(values)}
             ) == []
    end

    for presets <- [
          [],
          Enum.map(1..33, &{"preset-#{&1}", &1}),
          [{:ready, 1}, {"ready", 2}],
          [{true, 1}],
          [{nil, 1}],
          [{false, 1}],
          [{<<255>>, 1}],
          [{String.duplicate("n", 65), 1}],
          [{:unsafe, %{<<255>> => "value"}}],
          [{:unsafe, %URI{path: "/struct"}}]
        ] do
      base_value =
        case presets do
          [{_name, value} | _rest] -> value
          [] -> nil
        end

      assert Cast.declarations(
               %{settings: %{type: :preset, presets: presets}},
               %{settings: base_value}
             ) == []
    end

    assert Cast.declarations(
             %{title: %{type: :string}, ratio: %{type: :float}},
             %{title: <<255>>, ratio: 1}
           ) == []

    assert Cast.declarations(%{title: %{type: :string, untrusted: true}}, %{title: "Base"}) == []
  end

  test "cast, URL encoding and form helpers return typed failures for malformed API calls" do
    controls =
      Cast.declarations(
        %{
          title: %{type: :string},
          attempts: %{type: :integer},
          state: %{type: :select, values: [:ready, "paused"]},
          settings: %{type: :preset, presets: %{compact: %{gap: 4}}}
        },
        %{title: "Base", attempts: 3, state: :ready, settings: %{gap: 4}}
      )

    assert {:error, %Error{}} = Cast.cast(%{title: hd(controls)}, "title", "value")
    assert {:error, %Error{}} = Cast.cast(controls, :title, "value")

    assert {:error, %Error{}} =
             Cast.cast([%{name: "title", name_string: "title", type: :string}], "title", "value")

    assert {:error, %Error{}} = Cast.cast(controls, "title", <<255>>)
    assert {:error, %Error{}} = Cast.cast(controls, "attempts", <<255>>)

    assert {:error, %Error{}} = Cast.decode_value(controls, :title, "value")
    assert {:error, %Error{}} = Cast.decode_value(controls, "title", 1)
    assert {:error, %Error{}} = Cast.decode_value(controls, "attempts", "03")
    assert {:error, %Error{}} = Cast.decode_value(controls, "state", "ready")

    assert {:error, %Error{}} = Cast.encode_value(%{title: hd(controls)}, :title, "value")
    assert {:error, %Error{}} = Cast.encode_value(controls, :missing, "value")
    assert {:error, %Error{}} = Cast.encode_value(controls, :title, <<255>>)
    assert {:error, %Error{}} = Cast.encode_value(controls, :state, :missing)
    assert {:error, %Error{}} = Cast.encode_value(controls, :settings, %URI{})

    assert Cast.form_value(controls, :missing, "value") == ""
    assert Cast.form_value(%{title: hd(controls)}, :title, "value") == ""
    assert Cast.form_value(controls, "title", "value") == ""
  end

  test "URLState accepts empty, missing and valueless fields only at the right boundaries" do
    controls = url_controls()

    assert {:ok, nil} = URLState.encode_overrides(%{})
    assert {:ok, nil} = URLState.encode_overrides(%{}, controls)
    assert {:ok, "title=legacy"} = URLState.encode_overrides(%{title: "legacy"})
    assert {:error, %Error{details: %{kind: :override}}} = URLState.encode_overrides(%{}, %{})

    assert {:error, %Error{details: %{kind: :override}}} =
             URLState.encode_overrides(%{"title" => "no"}, controls)

    assert {:error, %Error{details: %{kind: :override}}} =
             URLState.encode_overrides(%URI{}, controls)

    assert {:ok, %{}} = URLState.decode_overrides(nil, controls)
    assert {:ok, %{}} = URLState.decode_overrides_from_uri("/book", controls)
    assert {:ok, %{}} = URLState.decode_overrides_from_uri("/book?o", controls)
    assert {:ok, %{}} = URLState.decode_overrides_from_uri("/book?o=", controls)
    assert {:ok, %{title: ""}} = URLState.decode_overrides("title", controls)

    assert {:error, %Error{details: %{kind: :override}}} = URLState.decode_overrides("", %{})

    assert {:error, %Error{details: %{kind: :override}}} =
             URLState.decode_overrides_from_uri("/book", %{})

    assert {:error, %Error{details: %{kind: :override}}} =
             URLState.decode_overrides_from_uri("/book?%ZZ=x", controls)

    assert {:error, %Error{details: %{kind: :override}}} =
             URLState.decode_overrides_from_uri("/book?%FF=x", controls)

    assert {:error, %Error{details: %{kind: :override}}} =
             URLState.decode_overrides_from_uri("/book?o=title%3D%25FF", controls)

    assert {:error, %Error{details: %{kind: :override}}} =
             URLState.decode_overrides_from_uri("/book?o&o=", controls)

    assert {:ok, %{route: %{"scenario" => ""}, view: %{}}} =
             URLState.decode_view_state("/book?scenario")

    assert {:ok, %{route: %{}, view: %{}}} = URLState.decode_view_state("/book?o")

    assert {:ok, nil} = URLState.encode_view_state(%{})
    assert {:ok, "scheme=dark"} = URLState.encode_view_state(%{"scheme" => "dark"})
    assert {:error, %Error{details: %{kind: :view}}} = URLState.encode_view_state(%{}, [])
    assert {:error, %Error{details: %{kind: :view}}} = URLState.decode_view_state("/book", [])

    assert {:error, %Error{details: %{kind: :view}}} =
             URLState.decode_state("/book", %{}, %{})
  end

  test "decode_state connects route, view and typed overrides with distinct validated inputs" do
    controls = url_controls()
    uri = "/book?scenario=primary&vw=834&o=title%3DShared+label"

    assert {:ok,
            %{
              route: %{"scenario" => "primary"},
              view: %{"vw" => "834"},
              overrides: %{title: "Shared label"}
            }} = URLState.decode_state(uri, controls)

    assert {:error, %Error{details: %{kind: :view}}} =
             URLState.decode_state("/book?scenario=primary&unknown=x", controls)

    assert {:error, %Error{details: %{kind: :override}}} =
             URLState.decode_state("/book?scenario=primary&o=unknown%3Dx", controls)
  end

  test "view-state encoders reject malformed maps and enforce dynamic choice allowlists" do
    assert {:error, %Error{details: %{kind: :view}}} =
             URLState.encode_view_state(%{"vw" => "834", :scheme => "dark"})

    assert {:error, %Error{details: %{kind: :view}}} = URLState.encode_view_state(%{"vw" => 834})

    assert {:ok, %{view: view}} =
             URLState.decode_view_state(
               "/book?theme=brand&direction=brand-direction&twin=admin&check=axe%3Afocus",
               %{
                 "theme" => ["brand"],
                 "direction" => ["brand-direction"],
                 "twin" => ["admin"],
                 "check" => ["axe:focus"]
               }
             )

    assert view == %{
             "theme" => "brand",
             "direction" => "brand-direction",
             "twin" => "admin",
             "check" => "axe:focus"
           }

    max_check = "a" <> String.duplicate(":", 127)
    assert {:ok, _} = URLState.decode_view_state("/book?check=" <> URI.encode_www_form(max_check))

    assert {:error, %Error{details: %{kind: :view}}} =
             URLState.decode_view_state("/book?check=" <> URI.encode_www_form(max_check <> ":"))

    for {query, choices} <- [
          {"theme=brand", %{"theme" => "brand"}},
          {"theme=brand", %{"theme" => nil}},
          {"theme=brand", %{"theme" => []}},
          {"theme=unlisted", %{"theme" => ["brand"]}},
          {"direction=Upper", %{}},
          {"twin=bad%20slug", %{}},
          {"check=bad%20id", %{}},
          {"check=unknown", %{"check" => ["axe"]}},
          {"locale=EN-us", %{}},
          {"locale=abcd", %{}},
          {"locale=e", %{}},
          {"scenario=primary&%ZZ=x", %{}}
        ] do
      assert {:error, %Error{details: %{kind: :view}}} =
               URLState.decode_view_state("/book?" <> query, choices)
    end

    for locale <- ["en", "eng", "zh-Hant-TW", "en-001"] do
      assert {:ok, %{view: %{"locale" => ^locale}}} =
               URLState.decode_view_state("/book?locale=" <> locale)
    end
  end

  test "patch_state validates preserved URLs, raw limits and encoded override limits atomically" do
    controls = url_controls()

    assert {:error, %Error{details: %{kind: :override}}} =
             URLState.patch_state("/book?scenario=primary&unknown=value", %{}, %{}, controls)

    assert {:error, %Error{details: %{kind: :override}}} =
             URLState.patch_state("/book?scenario=primary&o=title%3Dbad%ZZ", %{}, %{}, controls)

    assert {:error, %Error{details: %{kind: :override}}} =
             URLState.patch_state(
               "/book?scenario=primary&o=" <> String.duplicate("x", 2_049),
               %{},
               %{},
               controls
             )

    assert {:ok, "/book?scenario=primary"} =
             URLState.patch_state(
               "/book?scenario=primary&o=" <> String.duplicate("x", 2_048),
               %{},
               %{},
               controls
             )

    assert {:error, %Error{details: %{kind: :override}}} =
             URLState.patch_state("/book?scenario=primary&o=%FF", %{}, %{}, controls)

    assert {:ok, "/book?scenario=primary"} =
             URLState.patch_state(
               "/book?scenario=primary&o=title%3Dold",
               %{},
               %{},
               controls
             )

    assert {:error, %Error{details: %{kind: :override}}} =
             URLState.patch_state("/book", %{}, %{}, [], [])

    encoded_overrides = %{
      a: String.duplicate("?", 512),
      b: String.duplicate("?", 168)
    }

    assert {:ok, _payload} = URLState.encode_overrides(encoded_overrides, controls)

    assert {:error, %Error{details: %{kind: :override}}} =
             URLState.patch_state("/book?scenario=primary", %{}, encoded_overrides, controls)
  end

  test "state filtering and cleanup preserve only the route query" do
    assert URLState.without_state?(nil, nil)
    assert URLState.without_state?("scenario=", "scenario=")
    assert URLState.without_state?("scenario=primary&o=bad%ZZ&vw=834", "scenario=primary")

    assert URLState.without_overrides?("scenario=primary&scheme=dark", "scenario=primary")

    refute URLState.without_state?("scenario=%70rimary", "scenario=primary")
    refute URLState.without_state?("scenario", "scenario=")
    refute URLState.without_state?("scenario=primary&unknown=value", "scenario=primary")
    refute URLState.without_state?("scenario=primary", 42)
    refute URLState.without_state?("%ZZ=primary", "scenario=primary")

    assert {:ok, "/book?scenario=primary&scheme=dark"} =
             URLState.clear_overrides("/book?scenario=primary&o=bad%ZZ&scheme=dark")
  end

  defp url_controls do
    Cast.declarations(
      %{
        title: %{type: :string},
        attempts: %{type: :integer},
        a: %{type: :string},
        b: %{type: :string},
        c: %{type: :string},
        d: %{type: :string}
      },
      %{title: "Base", attempts: 3, a: "", b: "", c: "", d: ""}
    )
  end

  defp url_payloads do
    one_of([
      constant(:missing),
      constant(""),
      constant("%"),
      constant("title=first&title=second"),
      constant("title=<img src=x onerror=alert(1)>"),
      binary(max_length: 2_400)
    ])
  end

  defp override_uri(:missing), do: base_uri()

  defp override_uri(payload) when is_binary(payload),
    do: base_uri() <> "&o=" <> URI.encode_www_form(payload)

  defp base_socket do
    {:ok, socket} = BookLive.mount(%{}, %{"book" => Book}, %Phoenix.LiveView.Socket{})
    socket = assign(socket, :live_action, :journey)
    {:noreply, socket} = BookLive.handle_params(base_params(), base_uri(), socket)
    socket
  end

  defp base_params do
    %{"book_id" => "security_boundary", "story_id" => "controls", "scenario" => "primary"}
  end

  defp base_uri,
    do:
      "http://localhost/admin/dev/fablebook/book/security_boundary/journey/controls?scenario=primary"

  defp atom_count, do: :erlang.system_info(:atom_count)
end

defmodule Fablebook.Controls.SecurityBoundaryTest.Subject do
  use Phoenix.Component

  attr :title, :string, required: true

  def render(assigns), do: ~H"<p>{@title}</p>"
end

defmodule Fablebook.Controls.SecurityBoundaryTest.Book.Stories.Controls do
  alias Fablebook.Controls.SecurityBoundaryTest.Subject

  use Fablebook.Story,
    subject: &Subject.render/1,
    tier: :screen,
    controls: %{title: %{type: :string}}

  @scenario title: "Security controls", desc: "A compiled controls security test case."
  def primary, do: %{attrs: %{title: "Base title"}}
end

defmodule Fablebook.Controls.SecurityBoundaryTest.Book do
  def __fablebook_book__ do
    %{
      id: "security_boundary",
      title: "Security boundary",
      description: "A compiled Book for callback security tests.",
      path: "/admin/dev/fablebook",
      story_modules: [Fablebook.Controls.SecurityBoundaryTest.Book.Stories.Controls]
    }
  end
end
