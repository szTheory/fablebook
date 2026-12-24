---
id: INT-20261223-10
date: 2026-12-23
source: Owner review of the Logistify demo screens in the operator Book, phase 31 owner review
captured_by: Claude
context: The owner reviewed the failed-shipment console scenario, the driver app screens and the appearance picker in the live preview.
---

# Owner direction: realistic demo data, semantic status, no illustrative scaffolding

> "light mode picker light mode not working for me..."

> "random drive by feedback on http://127.0.0.1:4055/admin/dev/fablebook/book/operator/journey/dispatcher_recovery?scenario=failed_shipment wuoldnt u expect the "Failed" to have some kind of semantic like red-like situation b/c right now it's not exactly the most obvious"

> "also what is this 'Illustrative actions
>   Illustrative: Reassign
>   Illustrative: Try again' i dont like this purposeful fake text printouts in our UIs inside fablebook PLEASE only ever use realistic looking data shapes data consistenc examples consistent amount/volume of sample data populated realistic distirbution etc etc and carry the scenarios through consistnetly where it makes sense... we want a truthful realistic depiction of all screens/user flows data in fablebook... fan out consistent update"

> "in the examples in like http://127.0.0.1:4055/admin/dev/fablebook/book/operator/screen/driver_app?scenario=driver_next_stop can u sanity check these are actually realistic industry standard high level quality UX? like 'hand over 3 palettes' is that what u actually see if a driver..."

Directions:
- An explicit theme choice must win over the operating system preference, in both directions.
- Status words carry their semantic treatment: Failed reads as a failure, not a neutral label. The
  twin's own rule already says Failed is a Bad chip, Delivered an Ok chip and Delayed a Warn chip.
- No purpose-written placeholder text in any rendered screen ("Illustrative actions", "Illustrative:",
  "Not provided in source", "Illustrative result"). Every string on a screen is either real product
  copy or a real value from the sample records.
- Sample data must look like real operations data: consistent volumes, realistic distributions, and
  the same shipment, driver, stop and count carried through every screen that shows them.
- Demo screens are judged as real product UX: would a driver or dispatcher actually see this?
