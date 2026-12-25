---
id: INT-20261223-08
date: 2026-12-23
source: Owner review of the Logistify catalogue chrome, phase 31 owner review
captured_by: Claude
context: The owner asked for an appearance picker in the catalogue chrome and for keyboard access to the power features.
---

# Owner direction: an appearance picker and keyboard controls

> "can u put system/light/dark picker somewher inuitive in top nav bar or side bar... one or other... make it fit in visually elegant easy to use support keyboard scontrols for anything useful for power use inscluding ? for controls itself"

Directions:
- The catalogue chrome carries a System, Light and Dark appearance picker in one place (the sidebar),
  styled to belong to the chrome rather than added beside it.
- The choice persists across reloads and LiveView navigations, and System follows the viewer's OS
  setting while it is selected.
- The chrome is keyboard operable for power use, and `?` opens the Controls panel. The Controls panel
  lists the shortcuts it supports.
- The canvas keeps rendering the app under test in its own colours; the chrome theme never reaches
  the canvas document.
