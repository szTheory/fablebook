---
kind: job
id: job-dispatcher
status: confirmed
owner: "Fablebook"
reviewed: "2026-12-28"
section: "operator-console"
title: "Run the dispatch day"
flows:
  - title: "Dispatcher recovery"
    icon: "route"
    journey: "dispatcher-recovery"
  - title: "Review today’s shipments"
    scenario: "dispatch_board/dispatch_board"
  - title: "Find a failed shipment"
    scenario: "dispatch_board/board_failed_shipment"
  - title: "Reassign shipments in bulk"
    scenario: "dispatch_board/board_bulk_selected"
  - title: "Check the reassignment result"
    icon: "delivered"
    scenario: "dispatch_board/board_bulk_done"
  - title: "Assign a new shipment to a driver"
    icon: "assignment"
    status: "not-started"
  - title: "Schedule another delivery attempt"
    icon: "delivery-window"
    status: "not-started"
---
Plan the day, see every shipment and fix what went wrong, fast.
