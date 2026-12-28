---
kind: rule
id: known-source-differences
status: confirmed
owner: "Fablebook"
reviewed: "2026-12-28"
differences:
  - number: 1
    source: "Prose: 220px rail"
    contract: "156px rail"
    why: "The drawn board is the layout source; the Canvas is not a 1440px desktop"
  - number: 2
    source: "Prose: 48px top bar"
    contract: "44px top bar"
    why: "Same"
  - number: 3
    source: "Drawing: 12px row text"
    contract: "13px"
    why: "Brand floor is 12px and the dense-text token is 13px"
  - number: 4
    source: "Drawing: 11px column and rail labels"
    contract: "12px / 600 / 0.12em"
    why: "Brand forbids type below 12px; 12px is the label token"
  - number: 5
    source: "Drawing: 20px page title (off-hierarchy)"
    contract: "28px / 34px heading token"
    why: "20px is not a declared type value; the conformance check would fail"
  - number: 6
    source: "Drawing: 12px chips, filters, meta and buttons"
    contract: "13px"
    why: "12px is reserved for labels only"
  - number: 7
    source: "Source switches at a 900px viewport and hides the rail there"
    contract: "Switches at a 900px container for the table; the rail hides below 560px"
    why: "The Canvas is always narrower than a desktop; the rail is still useful at 560–900px"
  - number: 8
    source: "Bulk bar is single-line"
    contract: "May wrap below 560px"
    why: "Overflow guard at the Canvas minimum"
  - number: 9
    source: "Source keyboard model (J/K/X/Enter/Shift-click and slash)"
    contract: "No keyboard interaction"
    why: "The board is presentational; interaction is out of scope"
  - number: 10
    source: "Drawn typemark (SVG, mitre and orange unit)"
    contract: "Text Logistify, Archivo 700 22px"
    why: "No logo copy is permitted; the name-not-cleared notice stays on the Book description and provenance"
  - number: 11
    source: "State thumbnails: 12px text, 6px radius, 216px frames"
    contract: "13px text, 4px radius, real board"
    why: "Thumbnails are illustrations; the shared system uses the board's values"
  - number: 12
    source: "Drawing: the search field is a field"
    contract: "Static depiction, not an input"
    why: "Presentational Screen; nothing to type into"
  - number: 13
    source: "Drawing: 700 page title"
    contract: "600 heading weight"
    why: "The type scale uses two type weights; 700 is reserved for the wordmark"
  - number: 14
    source: "case-console-many lists four shipment ids and the page copy says 1 to 50 of 1,284"
    contract: "Four rows plus the pager count 1 to 50 of 1,284"
    why: "The pinned case records only four ids for the first page; the count is source copy"
  - number: 15
    source: "case-console-bulk lists two shipment ids and the count says 12 selected"
    contract: "Two selected rows plus the bulk count 12 selected"
    why: "The pinned case records two ids; the count is source copy"
  - number: 16
    source: "case-console-bulk-done lists one shipment id and names no replacement driver"
    contract: "One row, status Assigned, Driver Not provided, result 12 shipments reassigned."
    why: "The flow outcome is Assigned; the replacement driver is not in the source"
  - number: 17
    source: "case-console-boundary lists one shipment id and the cap copy says 500 selected, the most at once."
    contract: "One row plus the cap copy in the bulk bar"
    why: "The cap is a selection limit, not a row count"
  - number: 18
    source: "case-console-loading lists no shipment ids"
    contract: "Five skeleton rows"
    why: "The contract fixes five skeleton rows to preserve the layout"
  - number: 19
    source: "case-console-long-german-label lists one shipment id and four notes"
    contract: "One row plus the four language-tagged notes, wrapping to two lines at 88% width"
    why: "The notes are the long-text evidence; keep them in the source language"
  - number: 20
    source: "case-console-error simulates network offline"
    contract: "The error is depicted, not triggered"
    why: "The board is a static presentational Screen"
  - number: 21
    source: "case-console-empty has listState: empty"
    contract: "The empty state is depicted, not triggered"
    why: "The board is a static presentational Screen"
  - number: 22
    source: "The source has no one-row console case"
    contract: "one is a Story-scoped Waiver, not an invented screen"
    why: "Inventing a screen would add undeclared product content"
  - number: 23
    source: "Source notes are German and French"
    contract: "Notes keep their language and lang attributes; no translation"
    why: "The pinned strings are layout samples, not translations"
  - number: 24
    source: "Source viewport 1440×900"
    contract: "Canvas width; narrow four-track table default"
    why: "The Canvas is always narrower than a desktop"
  - number: 25
    source: "The failed shipment offers Reassign and Try again."
    contract: "The Dispatch board offers Reassign when nobody was at the dock."
    why: "A new delivery attempt needs separate scheduling. Try again leaves the intended action unclear."
---
Where this Book deliberately differs from the pinned source.
