defmodule Fablebook.StoryTest.Subject do
  @moduledoc false
  use Phoenix.Component

  attr :label, :string, default: "Fixture"

  def render(assigns) do
    ~H"<span data-label={@label}>Subject</span>"
  end
end

defmodule Fablebook.StoryTest.CanvasSubject do
  @moduledoc false
  use Phoenix.Component

  attr :label, :string, default: "Default label"
  slot :inner_block

  slot :items do
    attr :tone, :string, required: true
  end

  def render(assigns) do
    ~H"""
    <article data-label={@label}>
      <div class="default-slot">{render_slot(@inner_block)}</div>
      <ul>
        {render_slot(@items)}
      </ul>
    </article>
    """
  end
end

defmodule Fablebook.StoryTest.RichSlot do
  @moduledoc false
  use Phoenix.Component

  def content do
    assigns = %{}
    ~H"<strong>Rich Ω</strong>"
  end
end

defmodule Fablebook.StoryTest.InvalidRichSlot do
  @moduledoc false

  def content, do: {:safe, "<script>unsafe</script>"}
end

defmodule Fablebook.StoryTest.TemplateSubject do
  @moduledoc false
  use Phoenix.Component

  attr :unused, :any, default: nil
  def render(assigns), do: ~H"<span>{@unused}</span>"
end

defmodule Fablebook.StoryTest.InvalidSubject do
  @moduledoc false
  use Phoenix.Component

  attr :label, :string, default: nil
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule Fablebook.StoryTest.CanvasBook.Data do
  alias Fablebook.StoryTest.{CanvasSubject, RichSlot}

  use Fablebook.Story,
    subject: &CanvasSubject.render/1,
    tier: :primitive

  @scenario desc: "Data with text, slots and one captured rich function."
  def show do
    %{
      attrs: %{label: "Grüße <tag>"},
      slots: %{
        inner_block: "Retry <img>",
        items: [
          %{tone: "plain", content: "First <b>"},
          %{tone: "rich", content: &RichSlot.content/0}
        ]
      }
    }
  end
end

defmodule Fablebook.StoryTest.CanvasBook.Empty do
  alias Fablebook.StoryTest.Subject

  use Fablebook.Story,
    subject: &Subject.render/1,
    tier: :primitive

  @scenario desc: "Empty attrs and absent slots are valid."
  def show, do: %{attrs: %{}, slots: %{}}
end

defmodule Fablebook.StoryTest.CanvasBook.Template do
  alias Fablebook.StoryTest.TemplateSubject

  use Phoenix.Component

  use Fablebook.Story,
    subject: &TemplateSubject.render/1,
    tier: :primitive

  @scenario desc: "An arity-one Scenario returns a HEEx template."
  def composed(assigns), do: ~H"<main>Template Ω &lt;safe&gt;</main>"
end

defmodule Fablebook.StoryTest.CanvasBook.Invalid do
  alias Fablebook.StoryTest.{InvalidRichSlot, InvalidSubject, TemplateSubject}

  use Fablebook.Story,
    subject: &InvalidSubject.render/1,
    tier: :primitive

  @scenario desc: "A nil Scenario result becomes a typed rendering error."
  def nil_result, do: nil

  @scenario desc: "A raw HTML safe tuple cannot enter the Scenario output."
  def raw_markup, do: %{attrs: %{}, slots: %{inner_block: {:safe, "<script>unsafe</script>"}}}

  @scenario desc: "Arity-zero data cannot bypass the subject with a HEEx template."
  def rendered, do: TemplateSubject.render(%{})

  @scenario desc: "A rich slot capture must return a HEEx template."
  def invalid_rich_slot do
    %{attrs: %{}, slots: %{inner_block: &InvalidRichSlot.content/0}}
  end
end

defmodule Fablebook.StoryTest.Book.TypedJourney do
  alias Fablebook.StoryTest.Subject

  use Fablebook.Story,
    subject: &Subject.render/1,
    tier: :primitive

  @scenario title: "Single job",
            desc: "One declared job citation.",
            persona: "reviewer-v1",
            job: "JOB-01"
  def single, do: %{attrs: %{label: "One"}}

  @scenario desc: "Several declared job citations.",
            persona: "reviewer-v1",
            twin: "sample-tenant",
            job: ["JOB-02", "JOB-absent-from-canon"],
            state: [:happy, :error]
  def multiple, do: %{attrs: %{label: "Several"}}
end

defmodule Fablebook.StoryTest.SubjectKinds.ControlledComponent do
  use Phoenix.LiveComponent

  @impl Phoenix.LiveComponent
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule Fablebook.StoryTest.SubjectKinds.WaivedView do
  use Phoenix.LiveView

  @impl Phoenix.LiveView
  def mount(_params, _session, socket), do: {:ok, socket}

  @impl Phoenix.LiveView
  def render(assigns), do: ~H"<main>Waived fixture</main>"
end

defmodule Fablebook.StoryTest.Book.ControlledComponentStory do
  use Fablebook.Story,
    subject: Fablebook.StoryTest.SubjectKinds.ControlledComponent,
    tier: :area,
    controls: %{label: %{label: "Preview label", type: :text}}

  @scenario desc: "A controlled component declaration."
  def show, do: %{attrs: %{}}
end

defmodule Fablebook.StoryTest.Book.WaivedViewStory do
  use Fablebook.Story,
    subject: Fablebook.StoryTest.SubjectKinds.WaivedView,
    tier: :screen,
    waiver: %{reason: "The fixture exercises the explicit LiveView waiver."}

  @scenario desc: "A waived LiveView declaration."
  def show, do: %{attrs: %{}}
end

defmodule Fablebook.StoryTest.Book do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "story_test",
      title: "Story test",
      description: "A fixed Book for typed Story compilation tests.",
      path: "/fablebook",
      pages: [%{id: "overview", title: "Overview"}],
      story_modules: [Fablebook.StoryTest.Book.TypedJourney]
    }
  end
end

defmodule Fablebook.StoryTest.CanvasBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "story_canvas",
      title: "Story Canvas",
      description: "Typed rendering path fixture.",
      path: "/admin/dev/fablebook",
      story_modules: [
        Fablebook.StoryTest.CanvasBook.Data,
        Fablebook.StoryTest.CanvasBook.Empty,
        Fablebook.StoryTest.CanvasBook.Template,
        Fablebook.StoryTest.CanvasBook.Invalid
      ]
    }
  end
end

defmodule Fablebook.StoryTest.PageOnlyBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "page_only",
      title: "Page-only Book",
      description: "A valid Book with prose Pages and no Stories.",
      path: "/fablebook",
      pages: [%{id: "about", title: "About this Book"}]
    }
  end
end

defmodule Fablebook.StoryTest.InjectionProbe do
  @moduledoc false
  alias Fablebook.StoryTest.Subject

  defmacro capture_ast do
    caller = __CALLER__
    env = %{caller | requires: Enum.uniq([Fablebook.Story | caller.requires])}

    use_ast =
      quote do
        Fablebook.Story.__using__(
          subject: &Subject.render/1,
          tier: :primitive
        )
      end

    injected_ast = Macro.expand_once(use_ast, env)

    quote do
      @fablebook_test_injected_ast unquote(Macro.escape(injected_ast))
    end
  end
end

defmodule Fablebook.StoryTest.InjectionBudgetProbe do
  @moduledoc false
  alias Fablebook.StoryTest.InjectionProbe
  require InjectionProbe

  InjectionProbe.capture_ast()

  def injected_ast, do: @fablebook_test_injected_ast
end

defmodule Fablebook.StoryTest do
  use ExUnit.Case, async: false

  alias Fablebook.Catalog
  alias Fablebook.Render.Slots
  alias Fablebook.StoryTest.Book
  alias Fablebook.StoryTest.CanvasBook
  alias Fablebook.StoryTest.InjectionBudgetProbe
  alias Fablebook.StoryTest.PageOnlyBook
  alias Fablebook.StoryTest.SubjectKinds
  alias Phoenix.HTML.Safe

  setup do
    dir = Path.join(System.tmp_dir!(), "fablebook-story-#{System.unique_integer([:positive])}")
    File.mkdir_p!(dir)
    on_exit(fn -> File.rm_rf!(dir) end)
    {:ok, dir: dir}
  end

  test "typed Story metadata resolves through the normal Catalog path" do
    assert {:ok, catalog} = Catalog.build(Book)
    assert [%{id: "overview", title: "Overview"}] = catalog.pages

    assert [story] = catalog.stories
    assert story.id == "typed_journey"

    assert [single_declaration, multiple_declaration] =
             Book.TypedJourney.__fablebook_story__().scenarios

    assert single_declaration.metadata.job == "JOB-01"
    assert multiple_declaration.metadata.job == ["JOB-02", "JOB-absent-from-canon"]
    assert multiple_declaration.metadata.state == [:happy, :error]

    assert {:ok, single} =
             Fablebook.Catalog.resolve(catalog, "story_test", story.id, "single")

    assert single.id == "single"

    assert {:ok, multiple} =
             Fablebook.Catalog.resolve(catalog, "story_test", story.id, "multiple")

    assert multiple.id == "multiple"
  end

  test "Page-only Books retain declared Pages and have no Stories or Scenario ownership" do
    assert {:ok, catalog} = Catalog.build(PageOnlyBook)

    assert [%{id: "about", title: "About this Book"} = page] = catalog.pages
    refute Map.has_key?(page, :subject)
    refute Map.has_key?(page, :scenarios)
    assert catalog.stories == []
  end

  test "typed subject kind metadata retains controls and a Story-scoped waiver" do
    component =
      Book.ControlledComponentStory.__fablebook_story__()

    assert component.subject.kind == :module
    assert component.subject.module == SubjectKinds.ControlledComponent
    assert component.controls.label.label == "Preview label"

    view = Book.WaivedViewStory.__fablebook_story__()
    assert view.subject.kind == :module
    assert view.subject.module == SubjectKinds.WaivedView
    assert view.waiver.reason =~ "explicit LiveView waiver"
  end

  test "typed data renders escaped text, ordered named slots and captured HEEx in Canvas" do
    {html, _socket} = render_canvas("data", "show")

    assert html =~ "data-label=\"Grüße &lt;tag&gt;\""
    assert html =~ "Retry &lt;img&gt;"
    assert html =~ "First &lt;b&gt;"
    assert html =~ "<strong>Rich Ω</strong>"
    first_offset = html |> :binary.match("First &lt;b&gt;") |> elem(0)
    rich_offset = html |> :binary.match("<strong>Rich Ω</strong>") |> elem(0)
    assert first_offset < rich_offset
    assert length(String.split(html, "First &lt;b&gt;")) == 2
    refute html =~ "<img>"
    refute html =~ "<b>"
  end

  test "empty data, an arity-one HEEx Scenario, and invalid nil results use the Canvas boundary" do
    {empty_html, _empty_socket} = render_canvas("empty", "show")
    assert empty_html =~ "Subject"

    {template_html, _template_socket} = render_canvas("template", "composed")
    assert template_html =~ "<main>Template Ω &lt;safe&gt;</main>"

    {invalid_html, invalid_socket} = render_canvas("invalid", "nil_result")
    assert %Fablebook.Error{type: :invalid_scenario} = invalid_socket.assigns.scenario_result
    assert invalid_html =~ "Screen unavailable"

    {raw_html, _raw_socket} = render_canvas("invalid", "raw_markup")
    assert raw_html =~ "Screen unavailable"
    refute raw_html =~ "<script>"

    {rendered_html, _rendered_socket} = render_canvas("invalid", "rendered")
    assert rendered_html =~ "Screen unavailable"
    refute rendered_html =~ "<span></span>"

    {invalid_slot_html, _invalid_slot_socket} = render_canvas("invalid", "invalid_rich_slot")
    assert invalid_slot_html =~ "Screen unavailable"
    refute invalid_slot_html =~ "<script>"

    data = CanvasBook.Invalid.invalid_rich_slot()

    assert {:error, %Fablebook.Error{type: :invalid_scenario}} =
             Slots.build(data)
  end

  test "Story's expanded use output stays below twenty lines and the counter catches an over-budget AST" do
    injected = InjectionBudgetProbe.injected_ast()
    assert injected_lines(injected) <= 20

    over_budget =
      1..21
      |> Enum.map(fn index -> quote(do: @fablebook_probe(unquote(index))) end)
      |> then(&{:__block__, [], &1})

    assert injected_lines(over_budget) > 20
  end

  test "a malformed job citation reports its source, line, value, and correction", %{dir: dir} do
    source = """
    defmodule Fablebook.StoryTest.MalformedJob#{System.unique_integer([:positive])} do
      use Fablebook.Story, subject: &Fablebook.StoryTest.Subject.render/1, tier: :primitive
      @scenario desc: "Malformed job citation", job: ["JOB-01", 42]
      def invalid, do: %{attrs: %{}}
    end
    """

    path = Path.join(dir, "malformed_job.ex")
    File.write!(path, source)

    error = assert_raise CompileError, fn -> Code.compile_file(path) end

    assert error.file == path
    assert error.line == 4

    assert error.description ==
             "invalid Fablebook Story declaration value 42; each job citation must be a nonempty string ID"
  end

  test "a missing Scenario description reports the exact compile diagnostic", %{dir: dir} do
    source = """
    defmodule Fablebook.StoryTest.MissingDescription#{System.unique_integer([:positive])} do
      use Fablebook.Story, subject: &Fablebook.StoryTest.Subject.render/1, tier: :primitive
      @scenario title: "Missing description"
      def show, do: %{attrs: %{}}
    end
    """

    path = Path.join(dir, "missing_description.ex")
    File.write!(path, source)

    error = assert_raise CompileError, fn -> Code.compile_file(path) end

    assert error.file == path
    assert error.line == 4

    assert error.description ==
             "invalid Fablebook Story declaration value nil; add a nonempty desc describing the Scenario's situation"
  end

  test "missing and duplicate Story options report their declaration line", %{dir: dir} do
    cases = [
      {"tier: :primitive", "declare exactly one subject", "missing_subject"},
      {
        "subject: &Fablebook.StoryTest.Subject.render/1",
        "declare exactly one tier",
        "missing_tier"
      },
      {
        "subject: &Fablebook.StoryTest.Subject.render/1, tier: :staging",
        "choose :primitive, :pattern, :area, or :screen",
        "invalid_tier"
      },
      {
        "subject: &Fablebook.StoryTest.Subject.render/1, subject: &Fablebook.StoryTest.Subject.render/1, tier: :primitive",
        "declare each Story option once",
        "duplicate_subject"
      }
    ]

    Enum.each(cases, fn {options, correction, name} ->
      module_name = "Fablebook.StoryTest.InvalidOptions#{System.unique_integer([:positive])}"

      source = """
      defmodule #{module_name} do
        use Fablebook.Story, #{options}
        @scenario desc: "Invalid Story options."
        def show, do: %{attrs: %{}}
      end
      """

      path = Path.join(dir, "#{name}.ex")
      File.write!(path, source)

      error = assert_raise CompileError, fn -> Code.compile_file(path) end

      assert error.file == path
      assert error.line == 2
      assert error.description =~ correction
    end)
  end

  test "malformed Scenario metadata and state classes report source-local corrections", %{
    dir: dir
  } do
    cases = [
      {
        "bad_scenario_type",
        "@scenario \"not keyword metadata\"",
        "not keyword metadata",
        "use literal @scenario keyword metadata"
      },
      {
        "bad_state_scalar",
        "@scenario desc: \"Bad state\", state: 42",
        "42",
        "state classes"
      },
      {
        "unknown_state_class",
        "@scenario desc: \"Unknown state class\", state: :active",
        ":active",
        ":happy"
      },
      {
        "empty_state_list",
        "@scenario desc: \"Empty state list\", state: []",
        "[]",
        "state classes"
      },
      {
        "mixed_state_list",
        "@scenario desc: \"Mixed state list\", state: [:happy, \"bad\"]",
        "[:happy, \"bad\"]",
        "state classes"
      }
    ]

    Enum.each(cases, fn {name, scenario, invalid_value, correction} ->
      module_name = "Fablebook.StoryTest.InvalidScenario#{System.unique_integer([:positive])}"

      source = """
      defmodule #{module_name} do
        use Fablebook.Story, subject: &Fablebook.StoryTest.Subject.render/1, tier: :primitive
        #{scenario}
        def show, do: %{attrs: %{}}
      end
      """

      path = Path.join(dir, "#{name}.ex")
      File.write!(path, source)

      error = assert_raise CompileError, fn -> Code.compile_file(path) end

      assert error.file == path
      assert error.description =~ invalid_value
      assert error.description =~ correction
    end)
  end

  test "invalid Story sections and state classes report their declaration", %{dir: dir} do
    cases = [
      {"section_number", "section: 42", "42", "section"},
      {"section_blank", ~s(section: ""), ~s(""), "section"},
      {
        "unknown_state_class",
        "state_classes: [:happy, :not_a_class]",
        ":not_a_class",
        "state_classes"
      },
      {"empty_state_classes", "state_classes: []", "[]", "state_classes"},
      {"duplicate_state_class", "state_classes: [:happy, :happy]", "[:happy, :happy]",
       "duplicate"},
      {"unknown_viewport", "viewports: [:phone, :watch]", ":watch", "viewports"},
      {"empty_viewports", "viewports: []", "[]", "viewports"},
      {"duplicate_viewport", "viewports: [:phone, :phone]", "[:phone, :phone]", "duplicate"},
      {"unknown_platform", "platform: :watch", ":watch", "platform"}
    ]

    Enum.each(cases, fn {name, options, invalid_value, correction} ->
      module_name = "Fablebook.StoryTest.InvalidSection#{System.unique_integer([:positive])}"

      source = """
      defmodule #{module_name} do
        use Fablebook.Story, subject: &Fablebook.StoryTest.Subject.render/1, tier: :primitive, #{options}
        @scenario desc: "Invalid section options."
        def show, do: %{attrs: %{}}
      end
      """

      path = Path.join(dir, "#{name}.ex")
      File.write!(path, source)

      error = assert_raise CompileError, fn -> Code.compile_file(path) end

      assert error.file == path
      assert error.description =~ invalid_value
      assert error.description =~ correction
    end)
  end

  test "invalid Scenario waivers report their declaration", %{dir: dir} do
    cases = [
      {"waiver_string", ~s(waiver: "why"), ~s("why"), "waiver"},
      {"waiver_empty_map", "waiver: %{}", "%{}", "waiver"},
      {"waiver_blank_reason", ~s(waiver: %{reason: "  "}), ~s("  "), "waiver"},
      {
        "waiver_extra_key",
        ~s(waiver: %{reason: "ok", state: :happy}),
        "state",
        "waiver"
      }
    ]

    Enum.each(cases, fn {name, waiver, invalid_value, correction} ->
      module_name = "Fablebook.StoryTest.InvalidWaiver#{System.unique_integer([:positive])}"

      source = """
      defmodule #{module_name} do
        use Fablebook.Story, subject: &Fablebook.StoryTest.Subject.render/1, tier: :primitive
        @scenario desc: "Invalid Scenario waiver", #{waiver}
        def show, do: %{attrs: %{}}
      end
      """

      path = Path.join(dir, "#{name}.ex")
      File.write!(path, source)

      error = assert_raise CompileError, fn -> Code.compile_file(path) end

      assert error.file == path
      assert error.description =~ invalid_value
      assert error.description =~ correction
    end)
  end

  test "an ill-formed or misplaced phone_waiver reports its declaration", %{dir: dir} do
    shape = "phone_waiver must be a map with exactly a nonempty reason"
    blank = "write a nonempty waiver reason"
    misplaced = "phone_waiver is allowed only on a :screen Story"

    cases = [
      {"phone_string", :screen, ~s("why"), shape},
      {"phone_empty_map", :screen, "%{}", shape},
      {"phone_extra_key", :screen, ~s(%{reason: "ok", states: [:long]}), shape},
      {"phone_number_reason", :screen, "%{reason: 42}", shape},
      {"phone_blank_reason", :screen, ~s(%{reason: "  "}), blank},
      {"phone_computed", :screen, ~s|%{reason: String.upcase("why")}|, shape},
      {"phone_variable", :screen, "reason", shape},
      {"phone_primitive", :primitive, ~s(%{reason: "ok"}), misplaced},
      {"phone_pattern", :pattern, ~s(%{reason: "ok"}), misplaced},
      {"phone_area", :area, ~s(%{reason: "ok"}), misplaced}
    ]

    Enum.each(cases, fn {name, tier, waiver, correction} ->
      module_name = "Fablebook.StoryTest.InvalidPhone#{System.unique_integer([:positive])}"

      source = """
      defmodule #{module_name} do
        use Fablebook.Story, subject: &Fablebook.StoryTest.Subject.render/1, tier: #{inspect(tier)}, phone_waiver: #{waiver}
        @scenario desc: "Invalid phone Waiver."
        def show, do: %{attrs: %{}}
      end
      """

      path = Path.join(dir, "#{name}.ex")
      File.write!(path, source)

      error = assert_raise CompileError, fn -> Code.compile_file(path) end

      assert error.file == path
      assert error.line == 2
      assert error.description =~ correction
    end)
  end

  test "the public state-class set appends the new classes in canonical order" do
    assert Fablebook.Story.state_classes() == [
             :happy,
             :empty,
             :one,
             :many,
             :boundary,
             :loading,
             :error,
             :denied,
             :stale,
             :long,
             :intl,
             :huge,
             :failed,
             :bulk_selected,
             :bulk_done
           ]
  end

  test "Fablebook errors accept only the documented closed type set" do
    assert :unsupported_subject in Fablebook.Error.types()

    assert %Fablebook.Error{type: :invalid_scenario} =
             Fablebook.Error.new(:invalid_scenario, "Scenario data is invalid")

    assert_raise ArgumentError, fn -> Fablebook.Error.new(:unknown_error, "bad") end
  end

  defp injected_lines(ast) do
    ast
    |> Macro.to_string()
    |> String.split("\n", trim: true)
    |> length()
  end

  defp render_canvas(story_id, scenario_id) do
    {:ok, socket} =
      Fablebook.BookLive.mount(
        %{},
        %{"book" => CanvasBook},
        %Phoenix.LiveView.Socket{}
      )

    params = %{
      "book_id" => "story_canvas",
      "story_id" => story_id,
      "scenario_id" => scenario_id
    }

    uri = "http://localhost/admin/dev/fablebook/canvas/story_canvas/#{story_id}/#{scenario_id}"

    {:noreply, socket} =
      Fablebook.BookLive.handle_params(
        params,
        uri,
        Phoenix.Component.assign(socket, :live_action, :canvas)
      )

    html =
      socket.assigns
      |> Fablebook.BookLive.render()
      |> Safe.to_iodata()
      |> IO.iodata_to_binary()

    {html, socket}
  end
end
