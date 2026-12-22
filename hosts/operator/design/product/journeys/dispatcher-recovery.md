---
kind: journey
id: dispatcher-recovery
status: proposal
owner: "Fablebook"
reviewed: "2026-12-20"
title: "Dispatcher recovery"
job: "job-dispatcher"
provenance: ["persona-driver"]
steps:
  - title: "Report a problem at the stop"
    description: "The driver opens the problem report from their next stop."
    scenario: "driver_app/driver_next_stop"
    action: "Report a problem"
  - title: "Tell dispatch the stop failed"
    description: "The driver selects Nobody was there. The shipment becomes Failed."
    scenario: "driver_app/driver_failed_stop"
    action: "Nobody was there"
  - title: "Find the failed shipment"
    description: "The dispatcher sees the failed shipment and chooses Reassign."
    scenario: "dispatch_board/board_failed_shipment"
    action: "Reassign"
  - title: "Reassign the selected shipments"
    description: "The bulk action shows 12 selected shipments before reassignment."
    scenario: "dispatch_board/board_bulk_selected"
    action: "Reassign"
  - title: "Check the reassignment result"
    description: "The dispatcher sees that 12 shipments were reassigned."
    scenario: "dispatch_board/board_bulk_done"
---
A driver reports a failed stop so the dispatcher can reassign the shipment.
