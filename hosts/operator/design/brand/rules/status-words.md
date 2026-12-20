---
kind: rule
id: status-words
status: assumed
owner: "Fablebook"
reviewed: "2026-12-20"
---
Status is always a word; the chip is the scan aid, never the meaning.

Pending: created, not yet assigned to a driver. Neutral chip. Console and portal.
Assigned: a driver has it and has not left. Neutral chip. Console, portal and driver app.
In transit: on a vehicle, on its way. Neutral chip. Console, portal and driver app.
Delayed: will miss its window, still moving. Warn chip. Console and portal.
Failed: a delivery was tried and did not complete. Bad chip. Console, portal and driver app.
Delivered: received, the stop is closed. Ok chip. Console, portal and driver app.

Orange is never a status.
