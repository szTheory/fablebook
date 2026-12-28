---
kind: journey
id: dispatcher-recovery
status: confirmed
owner: "Fablebook"
reviewed: "2026-12-28"
title: "Dispatcher recovery"
job: "job-dispatcher"
provenance: ["persona-driver"]
steps:
  - title: "Check the next stop"
    description: "The driver checks their next stop and opens Report a problem when nobody is there."
    scenario: "driver_app/driver_next_stop"
    action: "Report a problem"
  - title: "Report a failed delivery"
    description: "The driver selects Nobody was there. The shipment becomes Failed."
    scenario: "driver_app/driver_failed_stop"
    action: "Nobody was there"
    outcome: "Failed"
    outcome_tone: "error"
  - title: "Find a failed shipment"
    description: "The dispatcher reads the note “Nobody was at the dock.” and chooses Reassign."
    scenario: "dispatch_board/board_failed_shipment"
    action: "Reassign"
  - title: "Reassign shipments in bulk"
    description: "The bulk action shows 12 selected shipments before reassignment."
    scenario: "dispatch_board/board_bulk_selected"
    action: "Reassign"
  - title: "Check the reassignment result"
    description: "The dispatcher sees that 12 shipments were reassigned."
    scenario: "dispatch_board/board_bulk_done"
    outcome: "Reassigned"
    outcome_tone: "success"
---
A driver reports a failed stop so the dispatcher can reassign the shipment.
