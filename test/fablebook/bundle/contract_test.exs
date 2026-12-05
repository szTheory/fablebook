defmodule Fablebook.Bundle.ContractTest do
  use ExUnit.Case, async: true

  alias Fablebook.Bundle.Contract
  alias Fablebook.BundleFixtures.{Badge, Bare, Undocumented}
  alias Fablebook.Render

  defp component(module, function),
    do: %{subject: %{kind: :component, module: module, function: function, arity: 1}}

  test "the operator subject derives exactly the operator Contract (mutant: change a projected key)" do
    assert Contract.derive(component(Render, :operator_content)) == Render.operator_contract()
  end

  test "a component without attrs or slots is missing with a null declaration" do
    assert Contract.derive(component(Bare, :bare)) == %{
             "status" => "missing",
             "declaration" => :null
           }
  end

  test "a module subject is missing with a null declaration" do
    entry = %{subject: %{kind: :module, module: Badge, function: nil, arity: nil}}

    assert Contract.derive(entry) == %{"status" => "missing", "declaration" => :null}
  end

  test "a component that is not compiled is missing" do
    assert %{"status" => "missing"} = Contract.derive(component(Fablebook.NoSuchModule, :nope))
    assert %{"status" => "missing"} = Contract.derive(%{})
  end

  test "attrs and slots use the string-key projection with null for absent docs" do
    assert %{"status" => "present", "declaration" => declaration} =
             Contract.derive(component(Badge, :badge))

    assert declaration["component"] == "Fablebook.BundleFixtures.Badge.badge/1"
    assert declaration["doc"] == "Renders a labelled badge for a Scenario."

    assert declaration["attrs"] == [
             %{
               "name" => "label",
               "type" => "string",
               "required" => true,
               "doc" => "Visible badge text."
             }
           ]

    assert [%{"name" => "inner_block", "required" => false, "attrs" => []}] =
             declaration["slots"]

    assert Map.keys(declaration) |> Enum.sort() == ["attrs", "component", "doc", "slots"]
  end

  test "a missing function doc and a missing attr doc are null" do
    assert %{"declaration" => %{"doc" => :null, "attrs" => [%{"doc" => :null}]}} =
             Contract.derive(component(Undocumented, :undocumented))
  end
end
