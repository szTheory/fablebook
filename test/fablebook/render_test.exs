defmodule Fablebook.RenderTest.Subject do
  @moduledoc false
  use Phoenix.Component

  attr :value, :string, required: true

  def show(assigns), do: ~H"<main>{@value}</main>"
end

defmodule Fablebook.RenderTest.Book.DispatcherRecovery do
  @moduledoc false
  use Fablebook.Story,
    subject: &Fablebook.Render.operator_content/1,
    tier: :screen

  @scenario desc: "A resolved dispatcher failure uses the compiled rendering entry."
  def failed_shipment do
    %{
      id: "failed_shipment",
      title: "A failed shipment",
      status: "Failed",
      summary: "Nobody was at the dock.",
      facts: [%{label: "Shipment", value: "LGX-0417-DE"}],
      action: ["Reassign"]
    }
  end
end

defmodule Fablebook.RenderTest.Book do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "render_test",
      title: "Render test",
      description: "A fixed Book for the detached renderer regression.",
      path: "/fablebook",
      pages: [],
      story_modules: [Fablebook.RenderTest.Book.DispatcherRecovery]
    }
  end
end

defmodule Fablebook.RenderTest do
  use ExUnit.Case, async: true

  alias Fablebook.{Catalog, Render}

  test "resolved failed shipment uses the compiled render entry like the operator data caller" do
    assert {:ok, catalog} = Catalog.build(Fablebook.RenderTest.Book)

    assert {:ok, entry} =
             Catalog.resolve(catalog, "render_test", "dispatcher_recovery", "failed_shipment")

    data = apply(entry.module, entry.function, [])
    assert {:ok, legacy_markup} = Render.render(data, %{}, :canvas)
    assert {:ok, compiled_markup} = Render.render(entry, %{}, :canvas)
    assert compiled_markup == legacy_markup
  end
end
