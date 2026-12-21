---
kind: journey
id: dispatcher-recovery
status: proposal
owner: "Fablebook"
reviewed: "2026-12-20"
job: "job-dispatcher"
steps:
  - title: "Report a problem at the stop"
  - title: "Tell dispatch the stop failed"
  - title: "Find the failed shipment"
    scenario: "dispatcher_recovery/failed_shipment"
  - title: "Reassign the selected shipments"
  - title: "Check the reassignment result"
    scenario: "dispatcher_recovery/bulk_reassignment"
---
A driver reports a failed stop so the dispatcher can reassign the shipment.
