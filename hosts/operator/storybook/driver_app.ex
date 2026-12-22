defmodule OperatorHost.Book.DriverApp do
  @moduledoc false

  use Fablebook.Story,
    subject: &OperatorHost.Components.StopScreen.stop/1,
    tier: :screen,
    section: "Driver app",
    state_classes: [
      :happy,
      :one,
      :empty,
      :loading,
      :error,
      :long,
      :intl,
      :many,
      :boundary,
      :failed,
      :bulk_selected,
      :bulk_done
    ],
    waiver: %{
      reason:
        "The pinned source's driver bulk case declares no bulk actions: a driver acts on one stop at a time and the console reassigns many. A driver bulk screen would invent product content.",
      states: [:bulk_selected, :bulk_done]
    }

  @source_commit "6189eb2f013496644ece948f287d69a6695c1156"
  @source_file "records/logistify/logistify-records.json"
  @source_url "https://github.com/szTheory/logistify-brand/blob/#{@source_commit}/#{@source_file}"

  @scenario title: "The next stop",
            desc: "Stop 7 of 12: address, instruction, Complete stop and Report a problem.",
            persona: "persona-driver",
            job: "job-driver",
            group: "Stop",
            state: [:happy, :one],
            tags: ["case-driver-next-stop"]
  def driver_next_stop do
    %{
      attrs: %{
        screen: :stop,
        state: :next_stop,
        scheme: "light",
        case_id: "case-driver-next-stop",
        label: "Next stop 7 of 12",
        address: "Rue de la Gare 4, Lyon",
        instruction: [%{text: "Hand over 3 pallets.", lang: nil}],
        lane: [:next, :upcoming, :upcoming, :upcoming, :upcoming],
        primary: %{label: "Complete stop"},
        secondary: %{label: "Report a problem"},
        citations: [
          citation("/cases/21"),
          citation("/copy/driver-next-label"),
          citation("/copy/driver-next-address"),
          citation("/copy/driver-next-instruction"),
          citation("/copy/driver-complete"),
          citation("/copy/driver-report"),
          citation("/stops/2"),
          citation("/shipments/0")
        ]
      }
    }
  end

  defp citation(pointer) do
    %{
      path: @source_file,
      pointer: pointer,
      section: "Driver app — JSON Pointer #{pointer}",
      url: @source_url
    }
  end
end
