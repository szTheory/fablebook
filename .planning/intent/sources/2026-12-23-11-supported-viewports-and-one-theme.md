---
id: INT-20261223-11
date: 2026-12-23
source: Owner review of the operator Book toolbar and canvas, phase 31 owner review
captured_by: Claude
context: The owner reviewed the driver app and dispatch board screens in the live preview, including the viewport control and the appearance picker.
---

# Owner direction: supported viewports, one theme across chrome and demo, full-height canvas

> "on like http://127.0.0.1:4055/admin/dev/fablebook/book/operator/screen/driver_app?scenario=driver_failed_stop&vw=390 for example if that is only mobile we shouldnt even show the tablet and laptop. if it's for mobile and tablet it should just show those. or maybe it Xs them out somehow clearly and on hover not supported for these screens or wahtever.."

> "the height of these screens shuldnt be forced to be so short let them take up full vertical... no border bottom like that so abrutly for examplf from http://127.0.0.1:4055/admin/dev/fablebook/book/operator/screen/dispatch_board?scenario=dispatch_board"

> "the fablebook system/dark/light picker should control the one in the demo app as well like an override... i'd think? what woul be most intuitive to me it would change them all. and then the in-ap canvas one could possibly override it if needed or maybe over complicatin?"

Directions:
- The viewport control offers only the viewports the current screen supports; a screen designed for a phone does
  not offer Tablet or Laptop.
- A screen fills the canvas vertically; the canvas does not cut it off at a hard bottom edge.
- The appearance picker drives the demo app rendered in the canvas as well as the catalog chrome. An in-canvas
  per-screen override is optional and only if it stays simple.
