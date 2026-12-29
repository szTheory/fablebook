defmodule OperatorHost.Book do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "operator",
      title: "Logistify",
      description:
        "A short dispatcher recovery flow from a fictional demo brand. The name is not cleared for real-world use.",
      path: "/admin/dev/fablebook",
      components: [
        %{
          id: "dispatch_board",
          subject: %{module: OperatorHost.Components.DispatchBoard, function: :board, arity: 1},
          tier: :screen,
          section: "Board"
        },
        %{
          id: "dispatcher_screen",
          subject: %{module: Fablebook.Render, function: :operator_content, arity: 1},
          tier: :screen,
          section: "Dispatcher"
        },
        %{
          id: "driver_app",
          subject: %{module: OperatorHost.Components.StopScreen, function: :stop, arity: 1},
          tier: :screen,
          section: "Driver app"
        }
      ],
      otp_app: :operator_host,
      namespace: OperatorHost.Book,
      story_modules: :discover,
      canon: [brand: "design/brand", product: "design/product"],
      bundle: [module: OperatorHost.Bundle]
    } |> Map.merge(OperatorHost.CatalogArtwork.options())
  end
end

defmodule OperatorHost.Book.DispatcherRecovery do
  alias OperatorHost.Records

  @sample_now "2026-11-10T14:20:00+01:00"
  @shipment_window %{
    "start" => "2026-11-10T14:00:00+01:00",
    "end" => "2026-11-10T16:00:00+01:00"
  }

  use Fablebook.Story,
    subject: &Fablebook.Render.operator_content/1,
    tier: :screen,
    viewports: [:tablet, :laptop, :fill],
    platform: :desktop,
    controls: %{summary: %{label: "Summary", type: :text}},
    section: "Dispatcher console",
    state_classes: [:happy, :error],
    waiver: %{
      reason:
        "The recovery panel opens on an already loaded shipment; the dispatch board carries loading and empty.",
      states: [:loading, :empty]
    },
    phone_waiver: %{
      reason: "The dispatcher console is a desktop surface; the driver app is the phone surface."
    }

  @source_commit "6189eb2f013496644ece948f287d69a6695c1156"
  @source_file "records/logistify/logistify-records.json"
  @source_url "https://github.com/szTheory/logistify-brand/blob/#{@source_commit}/#{@source_file}"

  @scenario title: "A failed shipment",
            desc: "A failed driver stop reaches the dispatcher, who sees the shipment as Failed.",
            persona: "persona-dispatcher",
            job: "job-dispatcher",
            group: "Exceptions",
            state: :error
  def failed_shipment do
    %{
      id: "failed_shipment",
      title: "A failed shipment",
      status: "Failed",
      summary: "Nobody was at the dock.",
      facts: [
        %{label: "Shipment", value: "LGX-0417-DE"},
        %{label: "Route", value: "Hamburg to Lyon"},
        %{label: "Driver", value: "M. Keller"},
        %{label: "Window", value: Records.display_window(@shipment_window, @sample_now)},
        %{label: "Weight", value: Records.display_weight(412)},
        %{label: "Status since", value: Records.display_instant(@sample_now, @sample_now)}
      ],
      action: ["Reassign", "Try again"],
      citations: [
        citation("/flows/1", "Dispatcher recovery flow"),
        citation("/cases/9", "A failed shipment"),
        citation("/shipments/0", "LGX-0417-DE"),
        citation("/drivers/0", "M. Keller"),
        citation("/events/2", "Failure event"),
        citation("/copy/console-failed-note", "Failure message"),
        citation("/copy/console-failed-reassign", "Reassign action"),
        citation("/copy/console-failed-retry", "Try again action")
      ]
    }
  end

  @scenario title: "Twelve shipments reassigned",
            desc: "The dispatcher sees the bulk reassignment result.",
            persona: "persona-dispatcher",
            job: "job-dispatcher",
            group: "Bulk operations",
            state: :happy
  def bulk_reassignment do
    %{
      id: "bulk_reassignment",
      title: "Twelve shipments reassigned",
      status: "Assigned",
      summary: "12 shipments reassigned.",
      facts: [
        %{label: "Action", value: "Reassign"},
        %{label: "Selected", value: "12 selected"},
        %{label: "Shipments", value: "LGX-0417-DE, LGX-0398-FR"}
      ],
      action: [],
      citations: [
        citation("/flows/1", "Dispatcher recovery flow"),
        citation("/cases/7", "Bulk selection and listed IDs"),
        citation("/cases/8", "Reassignment result"),
        citation("/copy/console-bulk-count", "Bulk count"),
        citation("/copy/console-bulk-reassign", "Reassign action")
      ]
    }
  end

  defp citation(pointer, section) do
    %{path: @source_file, section: "#{section} — JSON Pointer #{pointer}", url: @source_url}
  end
end

defmodule OperatorHost.Book.Session do
  @moduledoc false

  @doc false
  def session(conn) do
    %{
      "book" => OperatorHost.Book,
      "asset_base" => "/admin/dev/fablebook/assets",
      "csp_nonce_assign_key" => :csp_nonce,
      "csp_nonce" => conn.assigns[:csp_nonce]
    }
  end
end
