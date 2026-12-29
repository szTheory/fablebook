---
id: INT-20261228-04
date: 2026-12-28
source: Owner read-through of the Dispatcher recovery Journey
captured_by: Claude
context: Journey detail at ?book/operator/journeys/dispatcher-recovery, after Phase 31 merged
---

# Journeys read well; the sidebar should list journeys only

> "for this one ...#journey-step-5 'The dispatcher sees that 12 shipments were reassigned.' i dont
> see how tey aare just magically 're-assigned' but i guess that's a win for this fablebook iw as
> able to read thru that user journey and it all made sense enough for me to 'nitpick' that issue at
> the end so i would say the way these journeys are presented is pretty good now"

> "okay so in the sidebar we dont have to show each step under the journey... .it can just be a list
> of the journeys thsmelves"

Directions:

- The Journey presentation is accepted as good. Treat the step-5 wording as a content nitpick, not a
  regression in the presentation.
- A Journey step that states an outcome without the action that produced it leaves the reader asking
  how it happened. Step 4 describes the selection before reassignment and step 5 the result, so the
  reassignment itself is never described.
- The sidebar lists Journeys only. It does not nest steps. This supersedes only the sidebar-step
  requirement in INT-20261224-03; the rest of that entry stands. The Journey page keeps its own step
  index and current-step marking.
