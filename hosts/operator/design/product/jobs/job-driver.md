---
kind: job
id: job-driver
status: confirmed
owner: "Fablebook"
reviewed: "2026-12-28"
section: "driver-app"
title: "Work the stops"
flows:
  - title: "Dispatcher recovery"
    icon: "route"
    journey: "dispatcher-recovery"
  - title: "Check the next stop"
    scenario: "driver_app/driver_next_stop"
  - title: "Collect the recipient’s signature"
    scenario: "driver_app/driver_hand_over"
  - title: "Confirm delivery"
    icon: "delivered"
    scenario: "driver_app/driver_completed"
  - title: "Report a failed delivery"
    scenario: "driver_app/driver_failed_stop"
  - title: "Finish the route"
    icon: "stop"
    scenario: "driver_app/driver_boundary"
  - title: "Record a delivery photo"
    icon: "camera"
    status: "not-started"
---
See the next stop and finish it, with one hand, in daylight.
