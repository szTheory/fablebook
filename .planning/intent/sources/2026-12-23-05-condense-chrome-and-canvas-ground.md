---
id: INT-20261223-05
date: 2026-12-23
source: Owner messages in the v0.19 phase 31 owner review, reviewing the live catalog at 127.0.0.1:4055
captured_by: Claude
context: The owner reviewed the condensed toolbar and segmented state switcher, then sent three follow-ups on the same surface.
---

# Owner direction: condense the catalog chrome and match the canvas ground to the app

> "it needs .. okay controls still doesnt open for me that should be like a keyboard shortcuts type experience right? also it would be nice if we could condense all this nav and top bar display stuff significantly..."

> "this is just a LOT going on we can condense i'm sure if we're clever"

> "also see this? it's confusing we should be showing some kind of either white or black or the brand's bg (for light or dark) accordingly edge to edge [Image #2] at least for screens and user flows... take a page out of th notes of how storybook does it visually..."

> "im talking about like the preview canvas i guess u could say for screns/components of the UI in the fablebook"

> "of course we dont want to cross the streams between fablebook and the ui-under-test (duh right but just saying)"

Directions:
- Controls must open visibly and behave like a keyboard-shortcuts surface, not a panel parked
  below the fold under the canvas.
- Condense the catalog navigation and top-bar display chrome significantly; the breadcrumb row,
  page title, toolbar and state switcher together are too much.
- The preview canvas must show the app's own surface, white or dark or the brand background,
  edge to edge, for screens and user flows, following how Storybook frames its canvas.
- The Fablebook chrome and the UI under test must stay visually distinct; never let one read as
  the other.
