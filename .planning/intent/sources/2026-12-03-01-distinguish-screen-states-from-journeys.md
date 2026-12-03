---
id: INT-20261203-01
date: 2026-12-03
source: Direct owner feedback during Phase 10 visual review
captured_by: Codex
context: The Dispatcher Screen placed the failed shipment Scenario description directly under the Screen title, making one state read like the Screen or Journey description.
---

> So I think you're confusing something here. Journeys with screens. Like. u say dispatcher - 'A failed driver stop reaches the dispatcher, who sees the shipment as Failed.' but that's well i guess it could be one scenario or whatever we call it for a screen like showing the happy paths error cases and boundary conditions of the screen but it's not a journey. so if u wanted to express multiple sitautions/scenarios/states or whatever u should do that not just one...

> what im saying is we have journeys like this http://127.0.0.1:43991/admin/dev/fablebook/book/operator/journey/dispatcher_recovery?scenario=failed_shipment which should be multiple steps with screens kind of shown as u scroll down the page. but then we have the screens section olike  http://127.0.0.1:43991/admin/dev/fablebook/book/operator/screen/dispatcher_screen which should just be one screen (although we could click to show different happy paths error cases boundary conditions of that individual screen, so it's differen than a journey it's more like a focused view o that screen in different situations)

Keep the Screen identity independent of the selected Scenario. Show the Screen's authored states with their own descriptions. A Journey is ordered steps toward a job, which may reference those Screen states. Show the ordered steps of the fixed Dispatcher recovery Journey with previews where the Book has a rendered state. The exact Journey URL stays a walkthrough even if it points to one step. Keep missing previews visible.
