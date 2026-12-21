defmodule OperatorHost.Components.DispatchBoard do
  @moduledoc false

  use Phoenix.Component

  attr(:rows, :list, required: true)
  attr(:selected_ids, :list, required: true)
  attr(:scheme, :string, required: true)
  attr(:case_id, :string, required: true)
  attr(:citations, :list, required: true)

  def board(assigns) do
    ~H"""
    <div
      class="lx-board"
      data-scheme={@scheme}
      data-case-id={@case_id}
      data-source-ref={citation_pointer(@citations)}
    >
      <div class="lx-topbar">
        <span class="lx-wordmark">Logistify</span>
        <span class="lx-search"><span aria-hidden="true">/</span> Search shipments</span>
        <span class="lx-user">J. Okafor</span>
      </div>

      <div class="lx-shell">
        <nav class="lx-rail" aria-label="Product">
          <p class="lx-rail-group">Dispatch</p>
          <span class="lx-rail-item" aria-current="page">Board</span>
          <p class="lx-rail-group">Shipments</p>
          <span class="lx-rail-item">All shipments</span>
          <p class="lx-rail-group">Drivers</p>
          <span class="lx-rail-item">Roster</span>
          <p class="lx-rail-group">Settings</p>
          <span class="lx-rail-item">Depots</span>
        </nav>

        <main class="lx-main">
          <h1 class="lx-title">Dispatch board</h1>

          <div class="lx-filters">
            <span class="lx-filter"><b>Today</b></span>
            <span class="lx-filter"><b>Depot Hamburg</b></span>
            <span class="lx-filter"><b>Status Any</b></span>
          </div>

          <div
            class="lx-table"
            role="grid"
            aria-readonly="true"
            aria-multiselectable="true"
            aria-rowcount={length(@rows) + 1}
            aria-colcount="7"
            aria-label={"Dispatch board, #{length(@rows)} #{shipment_noun(length(@rows))}"}
          >
            <div class="lx-row lx-head" role="row">
              <span aria-hidden="true"></span>
              <span role="columnheader">Status</span>
              <span role="columnheader">Shipment</span>
              <span role="columnheader" class="lx-route">Route</span>
              <span role="columnheader" class="lx-driver">Driver</span>
              <span role="columnheader" class="lx-window">Window</span>
              <span role="columnheader" class="lx-weight">Weight</span>
            </div>

            <div
              :for={row <- @rows}
              class="lx-row"
              role="row"
              data-shipment-id={row.id}
              aria-selected={if row.id in @selected_ids, do: "true", else: "false"}
            >
              <span class="lx-check" aria-hidden="true"></span>
              <span role="gridcell">
                <span class={["lx-chip", row.status_class]}>{row.status}</span>
              </span>
              <span role="gridcell" class="lx-id">{row.id}</span>
              <span role="gridcell" class="lx-route">{row.route}</span>
              <span role="gridcell" class="lx-driver">{row.driver}</span>
              <span role="gridcell" class="lx-window">{row.window}</span>
              <span role="gridcell" class="lx-weight">{row.weight}</span>
            </div>
          </div>

          <div class="lx-bulk">
            <b class="lx-bulk-count">{length(@selected_ids)} selected</b>
            <button type="button" class="lx-bulk-button lx-bulk-main" aria-disabled="true">
              Reassign
            </button>
            <button type="button" class="lx-bulk-button" aria-disabled="true">Retry</button>
            <button type="button" class="lx-bulk-button" aria-disabled="true">Export</button>
          </div>
        </main>
      </div>

      <footer class="illustrative-notice" role="contentinfo">
        The Logistify name is a fictional demo name and is not cleared for real-world use.
        Records and actions are illustrative; no live dispatch or external changes.
      </footer>
    </div>
    """
  end

  defp citation_pointer([%{pointer: pointer} | _rest]) when is_binary(pointer), do: pointer
  defp citation_pointer(_citations), do: nil

  defp shipment_noun(1), do: "shipment"
  defp shipment_noun(_count), do: "shipments"
end

defmodule OperatorHost.Book.DispatchBoard do
  @moduledoc false

  use Fablebook.Story,
    subject: &OperatorHost.Components.DispatchBoard.board/1,
    tier: :screen,
    section: "Operator console"

  @source_commit "6189eb2f013496644ece948f287d69a6695c1156"
  @source_file "records/logistify/logistify-records.json"
  @source_url "https://github.com/szTheory/logistify-brand/blob/#{@source_commit}/#{@source_file}"

  @scenario title: "The dispatch board",
            desc:
              "Five shipments on one aligned board in light, two rows selected and the bulk bar raised.",
            persona: "persona-dispatcher",
            job: "job-dispatcher",
            group: "Board",
            state: :happy,
            tags: ["case-console-board"]
  def dispatch_board do
    %{
      attrs: %{
        rows: rows(),
        selected_ids: ["LGX-0417-DE", "LGX-0421-DE"],
        scheme: "light",
        case_id: "case-console-board",
        citations: [
          %{
            path: @source_file,
            pointer: "/cases/0",
            section: "Dispatch board — JSON Pointer /cases/0",
            url: @source_url
          }
        ]
      }
    }
  end

  defp rows do
    [
      %{
        status: "Failed",
        status_class: "lx-chip-failed",
        id: "LGX-0417-DE",
        route: "Hamburg to Lyon",
        driver: "M. Keller",
        window: "Today, 14:00 to 16:00 CET",
        weight: "412 kg"
      },
      %{
        status: "In transit",
        status_class: "lx-chip-neutral",
        id: "LGX-0421-DE",
        route: "Hamburg to Dijon",
        driver: "S. Brandt",
        window: "Today, 15:00 to 17:00 CET",
        weight: "1,280 kg"
      },
      %{
        status: "Delayed",
        status_class: "lx-chip-delayed",
        id: "LGX-0398-FR",
        route: "Lyon to Basel",
        driver: "A. Moreau",
        window: "Today, 13:00 to 15:00 CET",
        weight: "96 kg"
      },
      %{
        status: "Delivered",
        status_class: "lx-chip-delivered",
        id: "LGX-0377-DE",
        route: "Bremen to Hamburg",
        driver: "S. Brandt",
        window: "Today, 09:00 to 11:00 CET",
        weight: "2,040 kg"
      },
      %{
        status: "In transit",
        status_class: "lx-chip-neutral",
        id: "LGX-0430-FR",
        route: "Strasbourg to Lyon",
        driver: "J. Weber",
        window: "Tomorrow, 08:00 to 10:00 CET",
        weight: "740 kg"
      }
    ]
  end
end
