defmodule OperatorHost.Book.DriverApp do
  alias OperatorHost.Records

  @sample_now "2026-11-10T14:20:00+01:00"
  @stop_window %{"start" => "2026-11-10T14:00:00+01:00", "end" => "2026-11-10T16:00:00+01:00"}

  @moduledoc """
  The driver app's three screens as one Story with ten Scenarios.

  Every string is the pinned source copy, verbatim. The known source differences are recorded
  here rather than appended to the canon's `known-source-differences` entry, so the Foundations
  difference table stays unchanged:

  1. The completed screen keeps stop 7's address, shows the `Delivered` chip, advances the lane
     and removes the actions; its `Stop 7 of 12` label is composed from the source's
     `Stop {seq} of {total}` pattern, because the source case declares no post-confirmation copy.
  2. The completed case's `changing` value advances the route, but the screen keeps stop 7's
     address; the route position is carried by the lane, not by a second address.
  3. The loading prose says "The count says 'Loading'"; the declared copy entry
     `Loading your stops` wins.
  4. The German long case is a layout sample; the German lines and action keep `lang="de"` and
     no translation of the English shell is invented.
  5. The boundary stop's address is null; the screen renders nothing in the address position,
     never a dash or placeholder.
  6. The driver bulk case declares no bulk actions; `:bulk_selected` and `:bulk_done` are a
     Story-scoped reasoned waiver, not a screen.
  7. The source's driver viewport is 440 by 956; the column caps at 440 px and uses a 640 px
     minimum height with bottom-anchored content, because the Canvas is not a phone.
  8. The source's driver illustration is drawn at 60 percent; the contract uses the stated
     density values, not the drawing's scale.
  9. The hand-over picture names M. Keller as signing for 3 pallets and 412 kg, while the records
     make M. Dupont the recipient and M. Keller the driver with 6 pallets. The screen names the
     records' recipient, M. Dupont, and keeps the source summary verbatim.
  10. The dense-table picture uses `Zustellfenster überschritten` for a failure the records call
      `Nobody was there`; the German phrase stays a layout sample and the failed-reason screen
      uses the four declared reasons. The failed-reason screen names the stop and offers the
      declared `Back` copy as the way out of a mis-tap.
  11. The base shipment record is `Failed` while the completed case declares `Delivered`; the
      screen depicts the flow outcome and cites its case rather than rewriting the record.
  12. The steel link color is links only; the driver screens contain no links, so Steel appears
      zero times.
  13. The source requires at least 7:1 for body text; all driver text is Ink and Secondary is
      never used for text, because Secondary falls below the source's floor on both grounds.
  14. The source's every-state page illustrates fragments, not full screens; the stop screen's
      shell is reused across states and cited by the next-stop Scenario.
  15. The Book is titled `Logistify` and holds both the Dispatcher console and Driver app Sections;
      the sidebar, Foundations copy and pinned tests state that title.
  16. No screen carries an illustrative-notice footer; the owner removed the demo-name notice
      from the rendered UI, and the provenance record keeps it.
  17. The contract's Id role (16 px Red Hat Mono, never wrapped) is declared for ids; the
      next-stop, hand-over and failed-reason screens carry the shipment id in that role.
  18. The source names no map. The screens fill their empty top area with a decorative map panel
      drawn only from Ink, Panel and Hairline tokens. It carries no streets, labels, pins or
      data and is `aria-hidden`, so it is artwork, never information.

  The hand-over summary is `3 pallets, 412 kg.` even though the shipment has 6 pallets and the
  stop hands over 3; the copy is the source's declared string.
  """

  use Fablebook.Story,
    subject: &OperatorHost.Components.StopScreen.stop/1,
    tier: :screen,
    section: "Driver app",
    viewports: [:phone],
    platform: :mobile,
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
        recipient: "M. Dupont",
        window: Records.display_window(@stop_window, @sample_now),
        instruction: [%{text: "Hand over 3 pallets.", lang: nil}],
        load: "3 of 6 pallets",
        weight: Records.display_weight(412),
        shipment: "LGX-0417-DE",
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
          citation("/recipients/0"),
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
        skeletons: true,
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

  @scenario title: "The hand-over",
            desc: "The recipient signs; 3 pallets; Confirm delivery or Back.",
            persona: "persona-driver",
            job: "job-driver",
            group: "Hand-over and failure",
            state: :happy,
            tags: ["case-driver-hand-over"]
  def driver_hand_over do
    %{
      attrs: %{
        screen: :hand_over,
        state: :hand_over,
        scheme: "light",
        case_id: "case-driver-hand-over",
        title: "Recipient signs",
        summary: "3 pallets, 412 kg.",
        recipient: "M. Dupont",
        address: "Rue de la Gare 4, Lyon",
        load: "3 of 6 pallets",
        shipment: "LGX-0417-DE",
        primary: %{label: "Confirm delivery"},
        secondary: %{label: "Back"},
        citations: [
          citation("/cases/22"),
          citation("/copy/driver-sign-title"),
          citation("/copy/driver-sign-summary"),
          citation("/copy/driver-confirm"),
          citation("/copy/driver-back"),
          citation("/stops/2"),
          citation("/recipients/0")
        ]
      }
    }
  end

  @scenario title: "What happened?",
            desc: "Four one-tap reasons for a stop that did not complete.",
            persona: "persona-driver",
            job: "job-driver",
            group: "Hand-over and failure",
            state: :failed,
            tags: ["case-driver-failed-stop"]
  def driver_failed_stop do
    %{
      attrs: %{
        screen: :failed,
        state: :failed,
        scheme: "light",
        case_id: "case-driver-failed-stop",
        title: "What happened?",
        reasons: ["Nobody was there", "Refused", "Address not found", "Something else"],
        address: "Rue de la Gare 4, Lyon",
        recipient: "M. Dupont",
        shipment: "LGX-0417-DE",
        secondary: %{label: "Back"},
        citations: [
          citation("/cases/24"),
          citation("/copy/driver-failed-title"),
          citation("/copy/driver-failed-1"),
          citation("/copy/driver-failed-2"),
          citation("/copy/driver-failed-3"),
          citation("/copy/driver-failed-4"),
          citation("/copy/driver-back"),
          citation("/stops/2"),
          citation("/recipients/0")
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
