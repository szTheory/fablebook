defmodule Fablebook.Controls.DraftScenarioTest do
  use ExUnit.Case, async: true

  alias Fablebook.Controls.{Cast, DraftScenario}

  @controls Cast.declarations(
              %{
                enabled: %{type: :boolean},
                attempts: %{type: :integer},
                ratio: %{type: :float},
                title: %{type: :string},
                state: %{type: :select, values: [:ready, "paused"]},
                settings: %{
                  type: :preset,
                  presets: %{
                    compact: %{gap: 4},
                    spacious: %{a: {"x", 2}, z: [:ready, true]}
                  }
                }
              },
              %{
                enabled: true,
                attempts: 3,
                ratio: 0.5,
                title: "Initial",
                state: :ready,
                settings: %{gap: 4}
              }
            )

  test "generates deterministic Draft Scenario source from accepted values and presets" do
    overrides = %{
      enabled: false,
      attempts: 19,
      ratio: 1.2345678901234567,
      title: "Changed",
      state: :ready,
      settings: %{a: {"x", 2}, z: [:ready, true]}
    }

    assert {:ok, source} = DraftScenario.generate("Existing Scenario", @controls, overrides)
    assert {:ok, ^source} = DraftScenario.generate("Existing Scenario", @controls, overrides)

    assert source ==
             """
             @scenario title: "Copy of Existing Scenario",
                       desc: "TODO: describe this case"
             def draft_scenario do
               %{
                 attrs: %{
                   :"attempts" => 19,
                   :"enabled" => false,
                   :"ratio" => 1.2345678901234567,
                   :"settings" => %{:"a" => {\"x\", 2}, :\"z\" => [:\"ready\", true]},
                   :"state" => :"ready",
                   :"title" => "Changed"
                 }
               }
             end
             """
             |> String.trim_leading()
  end

  test "serializes empty maps and explicit empty strings deterministically" do
    assert {:ok, empty_source} = DraftScenario.generate("Primary", @controls, %{})

    assert empty_source ==
             "@scenario title: \"Copy of Primary\",\n" <>
               "          desc: \"TODO: describe this case\"\n" <>
               "def draft_scenario do\n  %{attrs: %{}}\nend\n"

    assert {:ok, source} = DraftScenario.generate("Primary", @controls, %{title: ""})
    assert source =~ "      :\"title\" => \"\"\n"
  end

  test "escapes quotes, backslashes, newlines, interpolation and controls while preserving Unicode" do
    value = "café \"quoted\" " <> <<92>> <> " path\n" <> <<35, 123>> <> "value}" <> <<0>>

    assert {:ok, source} = DraftScenario.generate("Primary", @controls, %{title: value})
    assert source =~ "café"
    assert source =~ "\\\"quoted\\\""
    assert source =~ <<92, 92, " path", 92, 110>>
    assert source =~ <<92, 35, 123, "value}">>
    assert source =~ <<92, "0">>
  end

  test "rejects unknown attrs and values outside their compiled declarations" do
    assert {:error, %{type: :invalid_attrs, details: %{kind: :draft_scenario}}} =
             DraftScenario.generate("Primary", @controls, %{unknown: "value"})

    assert {:error, %{type: :invalid_attrs, details: %{kind: :draft_scenario}}} =
             DraftScenario.generate("Primary", @controls, %{enabled: "false"})

    assert {:error, %{type: :invalid_attrs, details: %{kind: :draft_scenario}}} =
             DraftScenario.generate("Primary", @controls, %{state: :unlisted})

    assert {:error, %{type: :invalid_attrs, details: %{kind: :draft_scenario}}} =
             DraftScenario.generate("Primary", @controls, %{settings: %{gap: 99}})
  end
end
