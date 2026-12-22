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

  @scenario title: "Stop completed",
            desc: "The stop closes, the shipment shows Delivered and the lane advances.",
            persona: "persona-driver",
            job: "job-driver",
            group: "Stop",
            state: :happy,
            tags: ["case-driver-stop-completed"]
  def driver_completed do
    %{
      attrs: %{
        screen: :stop,
        state: :completed,
        scheme: "light",
        case_id: "case-driver-stop-completed",
        label: "Stop 7 of 12",
        address: "Rue de la Gare 4, Lyon",
        status: "Delivered",
        lane: [:done, :next, :upcoming, :upcoming, :upcoming],
        citations: [
          citation("/cases/23"),
          citation("/stops/2"),
          citation("/shipments/0"),
          citation("/display/status")
        ]
      }
    }
  end

  @scenario title: "No stops today",
            desc: "The driver has nothing to do.",
            persona: "persona-driver",
            job: "job-driver",
            group: "Route states",
            state: :empty,
            tags: ["case-driver-empty"]
  def driver_empty do
    %{
      attrs: %{
        screen: :stop,
        state: :empty,
        scheme: "light",
        case_id: "case-driver-empty",
        message: %{title: "No stops today.", body: "Rest well."},
        citations: [
          citation("/cases/25"),
          citation("/copy/driver-empty-title"),
          citation("/copy/driver-empty-hint")
        ]
      }
    }
  end

  @scenario title: "Loading stops",
            desc: "Skeleton bars keep the layout while the route loads.",
            persona: "persona-driver",
            job: "job-driver",
            group: "Route states",
            state: :loading,
            tags: ["case-driver-loading"]
  def driver_loading do
    %{
      attrs: %{
        screen: :stop,
        state: :loading,
        scheme: "light",
        case_id: "case-driver-loading",
        label: "Loading your stops",
        skeletons: 1,
        citations: [citation("/cases/26"), citation("/copy/driver-loading")]
      }
    }
  end

  @scenario title: "No signal",
            desc: "Stops are saved on the phone; the button retries.",
            persona: "persona-driver",
            job: "job-driver",
            group: "Route states",
            state: :error,
            tags: ["case-driver-offline"]
  def driver_offline do
    %{
      attrs: %{
        screen: :stop,
        state: :offline,
        scheme: "light",
        case_id: "case-driver-offline",
        message: %{
          title: "No signal.",
          body: "Your stops are saved on this phone.",
          role: "alert"
        },
        primary: %{label: "Try again"},
        citations: [
          citation("/cases/27"),
          citation("/copy/driver-offline-title"),
          citation("/copy/driver-offline-hint"),
          citation("/copy/driver-offline-action")
        ]
      }
    }
  end

  @scenario title: "Long German label",
            desc: "A German instruction and a call button at 88 percent width.",
            persona: "persona-driver",
            job: "job-driver",
            group: "Route states",
            state: [:long, :intl],
            tags: ["case-driver-long-german-label"]
  def driver_long do
    %{
      attrs: %{
        screen: :stop,
        state: :long,
        scheme: "light",
        case_id: "case-driver-long-german-label",
        label: "Next stop 7 of 12",
        address: "Rue de la Gare 4, Lyon",
        instruction: [
          %{text: "Zustellfenster überschritten", lang: "de"},
          %{text: "Rückfrage beim Disponenten offen. Bitte anrufen.", lang: "de"}
        ],
        lane: [:next, :upcoming, :upcoming, :upcoming, :upcoming],
        primary: %{label: "Disponent anrufen", lang: "de"},
        citations: [
          citation("/cases/28"),
          citation("/copy/driver-de-1"),
          citation("/copy/driver-de-2"),
          citation("/copy/driver-de-action")
        ]
      }
    }
  end

  @scenario title: "A long route",
            desc: "Stop 12 of 41 with the lane; the list loads as you scroll.",
            persona: "persona-driver",
            job: "job-driver",
            group: "Route states",
            state: :many,
            tags: ["case-driver-many"]
  def driver_many do
    %{
      attrs: %{
        screen: :stop,
        state: :many,
        scheme: "light",
        case_id: "case-driver-many",
        label: "Stop 12 of 41",
        address: "Rue de la Gare 4, Lyon",
        lane: [:next, :upcoming, :upcoming, :upcoming, :upcoming],
        primary: %{label: "Complete stop"},
        citations: [
          citation("/cases/29"),
          citation("/copy/driver-many-label"),
          citation("/stops/5")
        ]
      }
    }
  end

  @scenario title: "The last stop",
            desc: "Stop 41 of 41; completing it ends the route.",
            persona: "persona-driver",
            job: "job-driver",
            group: "Route states",
            state: :boundary,
            tags: ["case-driver-boundary"]
  def driver_boundary do
    %{
      attrs: %{
        screen: :stop,
        state: :boundary,
        scheme: "light",
        case_id: "case-driver-boundary",
        label: "Stop 41 of 41",
        message: %{title: "Last stop.", body: "Then you are done."},
        lane: [:next],
        primary: %{label: "Complete stop"},
        citations: [
          citation("/cases/30"),
          citation("/copy/driver-boundary-label"),
          citation("/copy/driver-boundary-title"),
          citation("/copy/driver-boundary-hint"),
          citation("/stops/8")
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
