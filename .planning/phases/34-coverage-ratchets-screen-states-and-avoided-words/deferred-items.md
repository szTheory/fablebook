## Deferred Items

- `scenario_empty_controls/primary` gaps in any registered generated run of the operator Book
  status: open
  **What:** `ScenarioEmptyControlsComponent` declares no attrs, so `declared_component_input` reports `declaration_metadata_missing` and rendering is not reached, which leaves `avoided_word` unchecked for that Scenario. Pre-existing since Phase 28; the host's generated cases are `register: false`, so nothing has run it.
  **Owner:** 34-03 Task 2. As planned it registers all 24 Scenario cases and requires an `avoided_word` `:pass` from each, which this Scenario cannot give yet.
  **Measured:** 2026-12-29 at 73ef9755, all 24 operator Scenarios through `check_scenario` with the four persona and job records 34-03 names: 23 pass, 1 gap.
