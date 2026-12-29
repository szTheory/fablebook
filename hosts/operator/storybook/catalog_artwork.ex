defmodule OperatorHost.CatalogArtwork do
  @moduledoc false

  def options do
    board = "M3 4h18v16H3zM3 9h18M9 9v11M6 13h.1m0 4h.1M12 13h6m-6 4h4"
    route = "M8 6a3 3 0 1 1-6 0 3 3 0 1 1 6 0m14 12a3 3 0 1 1-6 0 3 3 0 1 1 6 0M8 6h8a3 3 0 0 1 0 6H8a3 3 0 0 0 0 6h8"

    %{
      job_icons: %{
        "job-dispatcher" => board,
        "job-driver" => route,
        "camera" => "M3 7h4l2-3h6l2 3h4v13H3zM16 13a4 4 0 1 1-8 0 4 4 0 1 1 8 0"
      },
      catalog_stylesheet: "/assets/logistify-catalog.css",
      signal_note: "Orange is artwork, never a status.",
      type_samples: %{
        "typography.display" => "Logistify",
        "typography.heading" => "Dispatch board",
        "typography.body" => "One consignment, one id.",
        "typography.dense-text" => "LGX-0417-DE · Today",
        "typography.label" => "STATUS",
        "typography.ids-and-codes" => "LGX-0417-DE"
      },
      look_book: [
        {"Status chips and rows", "dispatch_board", "dispatch_board", OperatorHost.Components.DispatchBoard},
        {"Primary and secondary actions", "driver_app", "driver_hand_over", OperatorHost.Components.HandOver},
        {"Empty state", "dispatch_board", "board_empty", OperatorHost.Components.DispatchBoard},
        {"Loading", "dispatch_board", "board_loading", OperatorHost.Components.DispatchBoard},
        {"Reason choices", "driver_app", "driver_failed_stop", OperatorHost.Components.FailedReason}
      ],
      persona_tasks: %{
        "persona-dispatcher" => [
          {"Review today’s shipments", "dispatch_board", "dispatch_board", board},
          {"Find a failed shipment", "dispatch_board", "board_failed_shipment", "M16 10a6 6 0 1 1-12 0 6 6 0 1 1 12 0m-2 4 7 7M8 8l4 4m0-4-4 4"},
          {"Reassign shipments in bulk", "dispatch_board", "board_bulk_selected", "M3 7h17l-4-4m4 4-4 4M21 17H4l4-4m-4 4 4 4"}
        ],
        "persona-driver" => [
          {"Check the next stop", "driver_app", "driver_next_stop", route},
          {"Collect the recipient’s signature", "driver_app", "driver_hand_over", "M4 15 16 3l5 5L9 20l-6 1zM13 6l5 5M13 21h8"},
          {"Report a failed delivery", "driver_app", "driver_failed_stop", "M3 4h18v13H9l-6 5zM12 8v4m0 2h.1"}
        ]
      },
      term_groups: [
        {"People and companies", ~w(shipper carrier dispatcher driver recipient)},
        {"Freight", ~w(shipment pallet)},
        {"Route planning", ~w(route stop delivery-window assignment)},
        {"Delivery outcomes", ~w(delivered failed proof-of-delivery)}
      ],
      term_personas: %{"driver" => "persona-driver", "dispatcher" => "persona-dispatcher"},
      term_icons: %{
        "assignment" => "M9 5H5v17h14V5h-4M9 3h6v4H9zM8 14l3 3 5-6",
        "carrier" => "M2 17V5h12v12H8m6-8h5l3 4v4h-2m-4 0h-2M2 17h2M8 18a2 2 0 1 1-4 0 2 2 0 1 1 4 0m12 0a2 2 0 1 1-4 0 2 2 0 1 1 4 0",
        "delivered" => "M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0M7.5 12l3 3 6-6",
        "delivery-window" => "M3 5h18v16H3zM7 3v4m10-4v4M3 10h18M12 13v4h3",
        "failed" => "M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0M9 9l6 6m0-6-6 6",
        "pallet" => "M3 5h8v10H3zm10 0h8v10h-8zM2 18h20M4 18v3m8-3v3m8-3v3M2 21h20M7 5v3m10-3v3",
        "proof-of-delivery" => "M5 3h10l4 4v14H5zM15 3v5h4M8 11h5m-5 5 2 2 5-5",
        "recipient" => "M16 7a4 4 0 1 1-8 0 4 4 0 1 1 8 0M4 21a8 7 0 0 1 16 0",
        "route" => route,
        "shipment" => "M3 7l9-4 9 4v10l-9 4-9-4zM3 7l9 4 9-4m-9 4v10M7.5 5l9 4v4",
        "shipper" => "M3 10l9-7 9 7v11H3zM8 21v-9h8v9m-8-5h8M6 8h12",
        "stop" => "M19 10c0 5-7 12-7 12S5 15 5 10a7 7 0 1 1 14 0M15 10a3 3 0 1 1-6 0 3 3 0 1 1 6 0"
      },
      persona_illustrations: %{
        "persona-dispatcher" => &OperatorHost.PersonaIllustrations.dispatcher/1,
        "persona-driver" => &OperatorHost.PersonaIllustrations.driver/1
      }
    }
  end
end
