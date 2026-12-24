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
      catalog_stylesheet: "/assets/logistify-catalog.css",
      term_icons: %{
        "assignment" => "M9 5H5v17h14V5h-4M9 3h6v4H9zM8 14l3 3 5-6",
        "carrier" => "M2 17V5h12v12H8m6-8h5l3 4v4h-2m-4 0h-2M2 17h2M8 18a2 2 0 1 1-4 0 2 2 0 1 1 4 0m12 0a2 2 0 1 1-4 0 2 2 0 1 1 4 0",
        "delivered" => "M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0M7.5 12l3 3 6-6",
        "delivery-window" => "M3 5h18v16H3zM7 3v4m10-4v4M3 10h18M12 13v4h3",
        "failed" => "M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0M9 9l6 6m0-6-6 6",
        "pallet" => "M3 5h8v10H3zm10 0h8v10h-8zM2 18h20M4 18v3m8-3v3m8-3v3M2 21h20M7 5v3m10-3v3",
        "proof-of-delivery" => "M5 3h10l4 4v14H5zM15 3v5h4M8 11h5m-5 5 2 2 5-5",
        "recipient" => "M16 7a4 4 0 1 1-8 0 4 4 0 1 1 8 0M4 21a8 7 0 0 1 16 0",
        "route" => "M8 6a3 3 0 1 1-6 0 3 3 0 1 1 6 0m14 12a3 3 0 1 1-6 0 3 3 0 1 1 6 0M8 6h8a3 3 0 0 1 0 6H8a3 3 0 0 0 0 6h8",
        "shipment" => "M3 7l9-4 9 4v10l-9 4-9-4zM3 7l9 4 9-4m-9 4v10M7.5 5l9 4v4",
        "shipper" => "M3 10l9-7 9 7v11H3zM8 21v-9h8v9m-8-5h8M6 8h12",
        "stop" => "M19 10c0 5-7 12-7 12S5 15 5 10a7 7 0 1 1 14 0M15 10a3 3 0 1 1-6 0 3 3 0 1 1 6 0"
      },
      persona_illustrations: %{
        "persona-dispatcher" => &OperatorHost.PersonaIllustrations.dispatcher/1,
        "persona-driver" => &OperatorHost.PersonaIllustrations.driver/1
      },
      otp_app: :operator_host,
      namespace: OperatorHost.Book,
      story_modules: :discover,
      canon: [brand: "design/brand", product: "design/product"],
      bundle: [module: OperatorHost.Bundle]
    }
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
    section: "Operator console",
    state_classes: [:happy, :error]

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
