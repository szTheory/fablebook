defmodule OperatorHost.Components.DispatchBoard do
  @moduledoc false

  use Phoenix.Component

  attr(:rows, :list, required: true)
  attr(:selected_ids, :list, required: true)
  attr(:scheme, :string, required: true)
  attr(:case_id, :string, required: true)
  attr(:citations, :list, required: true)
  attr(:state, :atom, default: :happy)
  attr(:message, :map, default: nil)
  attr(:skeleton_rows, :integer, default: 0)
  attr(:pager, :map, default: nil)
  attr(:bulk, :map, default: nil)
  attr(:note, :map, default: nil)

  def board(assigns) do
    ~H"""
    <div
      class="lx-board"
      data-state={@state}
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
            aria-rowcount={rowcount(assigns)}
            aria-colcount="7"
            aria-label={"Dispatch board, #{length(@rows)} #{shipment_noun(length(@rows))}"}
            aria-busy={if @state == :loading, do: "true", else: nil}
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

            <div :if={@message} class="lx-row lx-message-row" role="row">
              <span role="gridcell" aria-colspan="7">
                <div class="lx-state" data-tone={if @state == :error, do: "error"} role={@message[:role]}>
                  <p class="lx-state-title">{@message.title}</p>
                  <p class="lx-state-body">{@message.body}</p>
                  <button type="button" class="lx-state-action" tabindex="-1" aria-disabled="true">
                    {@message.action}
                  </button>
                </div>
              </span>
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

            <div
              :for={_ <- skeleton_slots(assigns)}
              class="lx-row lx-skeleton-row"
              role="row"
              aria-hidden="true"
            >
              <span role="gridcell"><span class="lx-skeleton"></span></span>
              <span role="gridcell"><span class="lx-skeleton"></span></span>
              <span role="gridcell"><span class="lx-skeleton"></span></span>
              <span role="gridcell" class="lx-route"><span class="lx-skeleton"></span></span>
              <span role="gridcell" class="lx-driver"><span class="lx-skeleton"></span></span>
              <span role="gridcell" class="lx-window"><span class="lx-skeleton"></span></span>
              <span role="gridcell"><span class="lx-skeleton"></span></span>
            </div>

            <div :if={@note} class="lx-row lx-note" role="row">
              <span role="gridcell" aria-colspan="7">
                <div :if={@note.kind == :long} class="lx-note-long">
                  <p :for={line <- @note.lines} class="lx-note-line" lang={line.lang}>
                    {line.text}
                  </p>
                </div>
                <div :if={@note.kind == :failed} class="lx-note-row">
                  <p class="lx-note-lead">{@note.lead}</p>
                  <span class="lx-note-actions">
                    <button
                      :for={action <- @note.actions}
                      type="button"
                      class="lx-note-action"
                      tabindex="-1"
                      aria-disabled="true"
                    >
                      {action}
                    </button>
                  </span>
                </div>
              </span>
            </div>
          </div>

          <div :if={@pager} class="lx-pager">
            <span class="lx-pager-count">{@pager.count}</span>
            <button
              type="button"
              class={pager_class(@pager.previous)}
              tabindex="-1"
              aria-disabled="true"
            >
              Previous
            </button>
            <button
              type="button"
              class={pager_class(@pager.next)}
              tabindex="-1"
              aria-disabled="true"
            >
              Next
            </button>
          </div>

          <div :if={@state == :happy} class="lx-bulk">
            <b class="lx-bulk-count">{length(@selected_ids)} selected</b>
            <button type="button" class="lx-bulk-button lx-bulk-main" aria-disabled="true">
              Reassign
            </button>
            <button type="button" class="lx-bulk-button" aria-disabled="true">Retry</button>
            <button type="button" class="lx-bulk-button" aria-disabled="true">Export</button>
          </div>

          <div :if={@state != :happy and @bulk} class="lx-bulk">
            <b class="lx-bulk-count">{@bulk.lead}</b>
            <button
              :for={button <- Map.get(@bulk, :buttons, [])}
              type="button"
              class={bulk_class(button)}
              aria-disabled="true"
            >
              {button.label}
            </button>
          </div>
        </main>
      </div>
    </div>
    """
  end

  defp citation_pointer([%{pointer: pointer} | _rest]) when is_binary(pointer), do: pointer
  defp citation_pointer(_citations), do: nil

  defp rowcount(%{state: :empty}), do: 2
  defp rowcount(%{state: :error}), do: 2
  defp rowcount(%{state: :loading, skeleton_rows: rows}), do: rows + 1
  defp rowcount(%{state: state, rows: rows}) when state in [:long, :failed], do: length(rows) + 2
  defp rowcount(%{rows: rows}), do: length(rows) + 1

  defp skeleton_slots(%{state: :loading, skeleton_rows: rows}) when rows > 0, do: 1..rows
  defp skeleton_slots(_assigns), do: []

  defp pager_class(:disabled), do: "lx-pager-button lx-pager-button-disabled"
  defp pager_class(_side), do: "lx-pager-button"

  defp bulk_class(%{main: true}), do: "lx-bulk-button lx-bulk-main"
  defp bulk_class(_button), do: "lx-bulk-button"

  defp shipment_noun(1), do: "shipment"
  defp shipment_noun(_count), do: "shipments"
end

defmodule OperatorHost.Book.DispatchBoard do
  @moduledoc """
  The Dispatcher console board and its states.

  The reassigned row's driver, R. Lindqvist, is an authored sample value: the source flow
  says the shipment has a new driver but names none, and a board cell never prints a
  placeholder.
  """

  alias OperatorHost.Records

  @sample_now "2026-11-10T14:20:00+01:00"

  use Fablebook.Story,
    subject: &OperatorHost.Components.DispatchBoard.board/1,
    tier: :screen,
    viewports: [:tablet, :laptop, :fill],
    platform: :desktop,
    section: "Dispatcher console",
    state_classes: [
      :happy,
      :empty,
      :loading,
      :error,
      :long,
      :intl,
      :many,
      :boundary,
      :failed,
      :bulk_selected,
      :bulk_done,
      :one
    ],
    waiver: %{
      reason:
        "The pinned source declares no one-row console case; the boundary case is the nearest single-row evidence and is already distinct.",
      states: [:one]
    },
    phone_waiver: %{
      reason: "The dispatcher console is a desktop surface; the driver app is the phone surface."
    }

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

  @scenario title: "Empty board",
            desc: "No shipment matches the filters.",
            persona: "persona-dispatcher",
            job: "job-dispatcher",
            group: "Board states",
            state: :empty,
            tags: ["case-console-empty"]
  def board_empty do
    %{
      attrs: %{
        rows: [],
        selected_ids: [],
        scheme: "dark",
        case_id: "case-console-empty",
        state: :empty,
        message: %{
          title: "No shipments match these filters.",
          body: "Clear a filter or widen the dates.",
          action: "Clear filters"
        },
        citations: [
          citation("/cases/1"),
          citation("/copy/console-empty-title"),
          citation("/copy/console-empty-hint"),
          citation("/copy/console-empty-action")
        ]
      }
    }
  end

  @scenario title: "Loading board",
            desc: "Skeleton rows keep the layout; the count says Loading.",
            persona: "persona-dispatcher",
            job: "job-dispatcher",
            group: "Board states",
            state: :loading,
            tags: ["case-console-loading"]
  def board_loading do
    %{
      attrs: %{
        rows: [],
        selected_ids: [],
        scheme: "dark",
        case_id: "case-console-loading",
        state: :loading,
        skeleton_rows: 5,
        bulk: %{lead: "Loading"},
        citations: [citation("/cases/2"), citation("/copy/console-loading")]
      }
    }
  end

  @scenario title: "Board could not load",
            desc: "The board names what failed and offers Try again.",
            persona: "persona-dispatcher",
            job: "job-dispatcher",
            group: "Board states",
            state: :error,
            tags: ["case-console-error"]
  def board_error do
    %{
      attrs: %{
        rows: [],
        selected_ids: [],
        scheme: "dark",
        case_id: "case-console-error",
        state: :error,
        message: %{
          title: "Could not load shipments.",
          body: "The board was last updated at 14:20 CET.",
          action: "Try again",
          role: "alert"
        },
        citations: [
          citation("/cases/3"),
          citation("/copy/console-error-title"),
          citation("/copy/console-error-hint"),
          citation("/copy/console-error-action")
        ]
      }
    }
  end

  @scenario title: "Long German and French labels",
            desc: "Notes at 88 percent width wrap to two lines.",
            persona: "persona-dispatcher",
            job: "job-dispatcher",
            group: "Board states",
            state: [:long, :intl],
            tags: ["case-console-long-german-label"]
  def board_long do
    %{
      attrs: %{
        rows: [delayed_row()],
        selected_ids: [],
        scheme: "dark",
        case_id: "case-console-long-german-label",
        state: :long,
        note: %{
          kind: :long,
          lines: [
            %{lang: "de", text: "Zustellfenster überschritten"},
            %{lang: "de", text: "Rückfrage beim Disponenten offen"},
            %{lang: "fr", text: "Livraison reportée d’une heure"},
            %{lang: "fr", text: "Destinataire prévenu"}
          ]
        },
        citations: [
          citation("/cases/4"),
          citation("/copy/console-de-1"),
          citation("/copy/console-de-2"),
          citation("/copy/console-fr-1"),
          citation("/copy/console-fr-2")
        ]
      }
    }
  end

  @scenario title: "Many shipments",
            desc: "The first page of 1,284 shipments with pagination.",
            persona: "persona-dispatcher",
            job: "job-dispatcher",
            group: "Board states",
            state: :many,
            tags: ["case-console-many"]
  def board_many do
    %{
      attrs: %{
        rows: [failed_row(), in_transit_dijon_row(), delayed_row(), delivered_row()],
        selected_ids: [],
        scheme: "dark",
        case_id: "case-console-many",
        state: :many,
        pager: %{count: "1 to 50 of 1,284", previous: :disabled, next: :enabled},
        citations: [citation("/cases/5"), citation("/copy/console-many-page")]
      }
    }
  end

  @scenario title: "Last page and selection limit",
            desc: "The last page disables Next; the selection stops at 500.",
            persona: "persona-dispatcher",
            job: "job-dispatcher",
            group: "Board states",
            state: :boundary,
            tags: ["case-console-boundary"]
  def board_boundary do
    %{
      attrs: %{
        rows: [delivered_row()],
        selected_ids: [],
        scheme: "dark",
        case_id: "case-console-boundary",
        state: :boundary,
        pager: %{count: "1,251 to 1,284 of 1,284", previous: :enabled, next: :disabled},
        bulk: %{lead: "500 selected, the most at once."},
        citations: [
          citation("/cases/6"),
          citation("/copy/console-boundary-page"),
          citation("/copy/console-boundary-cap")
        ]
      }
    }
  end

  @scenario title: "A failed shipment",
            desc: "The row explains why delivery failed and offers Reassign.",
            persona: "persona-dispatcher",
            job: "job-dispatcher",
            group: "Board states",
            state: :failed,
            tags: ["case-console-failed-shipment"]
  def board_failed_shipment do
    %{
      attrs: %{
        rows: [failed_row()],
        selected_ids: ["LGX-0417-DE"],
        scheme: "dark",
        case_id: "case-console-failed-shipment",
        state: :failed,
        note: %{
          kind: :failed,
          lead: "Nobody was at the dock.",
          actions: ["Reassign"]
        },
        citations: [
          citation("/cases/9"),
          citation("/copy/console-failed-note"),
          citation("/copy/console-failed-reassign")
        ]
      }
    }
  end

  @scenario title: "Twelve selected",
            desc: "The bulk bar names the count and offers Reassign, Retry and Export.",
            persona: "persona-dispatcher",
            job: "job-dispatcher",
            group: "Board states",
            state: :bulk_selected,
            tags: ["case-console-bulk"]
  def board_bulk_selected do
    %{
      attrs: %{
        rows: [failed_row(), delayed_row()],
        selected_ids: ["LGX-0417-DE", "LGX-0398-FR"],
        scheme: "dark",
        case_id: "case-console-bulk",
        state: :bulk_selected,
        bulk: %{
          lead: "12 selected",
          buttons: [
            %{label: "Reassign", main: true},
            %{label: "Retry"},
            %{label: "Export"}
          ]
        },
        citations: [
          citation("/cases/7"),
          citation("/copy/console-bulk-count"),
          citation("/copy/console-bulk-reassign"),
          citation("/copy/console-bulk-retry"),
          citation("/copy/console-bulk-export")
        ]
      }
    }
  end

  @scenario title: "Twelve reassigned",
            desc: "After Reassign the bar reports the result: “12 shipments reassigned.”",
            persona: "persona-dispatcher",
            job: "job-dispatcher",
            group: "Board states",
            state: :bulk_done,
            tags: ["case-console-bulk-done"]
  def board_bulk_done do
    %{
      attrs: %{
        rows: [assigned_row()],
        selected_ids: [],
        scheme: "dark",
        case_id: "case-console-bulk-done",
        state: :bulk_done,
        bulk: %{lead: "12 shipments reassigned."},
        citations: [
          citation("/cases/8"),
          citation("/shipments/0"),
          citation("/flows/1"),
          citation("/copy/console-bulk-count"),
          citation("/copy/console-bulk-reassign")
        ]
      }
    }
  end

  defp window(start, finish), do: %{"start" => start, "end" => finish}

  defp citation(pointer) do
    %{
      path: @source_file,
      pointer: pointer,
      section: "Dispatch board — JSON Pointer #{pointer}",
      url: @source_url
    }
  end

  defp rows do
    [
      failed_row(),
      in_transit_dijon_row(),
      delayed_row(),
      delivered_row(),
      in_transit_strasbourg_row()
    ]
  end

  defp failed_row do
    %{
      status: "Failed",
      status_class: "lx-chip-failed",
      id: "LGX-0417-DE",
      route: "Hamburg to Lyon",
      driver: "M. Keller",
      window:
        Records.display_window(
          window("2026-11-10T14:00:00+01:00", "2026-11-10T16:00:00+01:00"),
          @sample_now
        ),
      weight: Records.display_weight(412)
    }
  end

  defp in_transit_dijon_row do
    %{
      status: "In transit",
      status_class: "lx-chip-neutral",
      id: "LGX-0421-DE",
      route: "Hamburg to Dijon",
      driver: "S. Brandt",
      window:
        Records.display_window(
          window("2026-11-10T15:00:00+01:00", "2026-11-10T17:00:00+01:00"),
          @sample_now
        ),
      weight: Records.display_weight(1280)
    }
  end

  defp delayed_row do
    %{
      status: "Delayed",
      status_class: "lx-chip-delayed",
      id: "LGX-0398-FR",
      route: "Lyon to Basel",
      driver: "A. Moreau",
      window:
        Records.display_window(
          window("2026-11-10T13:00:00+01:00", "2026-11-10T15:00:00+01:00"),
          @sample_now
        ),
      weight: Records.display_weight(96)
    }
  end

  defp delivered_row do
    %{
      status: "Delivered",
      status_class: "lx-chip-delivered",
      id: "LGX-0377-DE",
      route: "Bremen to Hamburg",
      driver: "S. Brandt",
      window:
        Records.display_window(
          window("2026-11-10T09:00:00+01:00", "2026-11-10T11:00:00+01:00"),
          @sample_now
        ),
      weight: Records.display_weight(2040)
    }
  end

  defp in_transit_strasbourg_row do
    %{
      status: "In transit",
      status_class: "lx-chip-neutral",
      id: "LGX-0430-FR",
      route: "Strasbourg to Lyon",
      driver: "J. Weber",
      window:
        Records.display_window(
          window("2026-11-11T08:00:00+01:00", "2026-11-11T10:00:00+01:00"),
          @sample_now
        ),
      weight: Records.display_weight(740)
    }
  end

  defp assigned_row do
    failed_row()
    |> Map.merge(%{
      status: "Assigned",
      status_class: "lx-chip-neutral",
      driver: "R. Lindqvist"
    })
  end
end
