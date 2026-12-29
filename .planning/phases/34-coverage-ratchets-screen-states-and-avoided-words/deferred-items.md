## Deferred Items

- `scenario_empty_controls/primary` gaps in any registered generated run of the operator Book
  status: resolved
  **Resolved:** 2026-12-29 at 0746af92, 34-03 declared one attr on the fixture component.
  **What:** `ScenarioEmptyControlsComponent` declares no attrs, so `declared_component_input` reports `declaration_metadata_missing` and rendering is not reached, which leaves `avoided_word` unchecked for that Scenario. Pre-existing since Phase 28; the host's generated cases are `register: false`, so nothing has run it.
  **Owner:** 34-03 Task 2. As planned it registers all 24 Scenario cases and requires an `avoided_word` `:pass` from each, which this Scenario cannot give yet.
  **Measured:** 2026-12-29 at 73ef9755, all 24 operator Scenarios through `check_scenario` with the four persona and job records 34-03 names: 23 pass, 1 gap.

- A function component that declares no `attr` or `slot` cannot pass its generated test
  status: open
  **What:** `declared_component_input` reports `declaration_metadata_missing` for it, so rendering is not reached and `avoided_word` never reads its copy. It fails loudly, so it is not a false pass. The item above fixed only the operator fixture; the library behaviour is unchanged.
  **Source:** code review IN-04, 2026-12-29. Needs a decision on what a component with no declared inputs should be checked against.

- `Fablebook.Story` accepts some non-literal option values as literal tuples
  status: open
  **What:** `literal_ast/1` treats any three-element AST node (a call, variable or module attribute) as a literal tuple, so for example `controls: %{label: String.upcase("x")}` compiles and keeps the unevaluated syntax as data. Nothing is evaluated. `phone_waiver:` still rejects these, because its reason must be a string. Pre-existing for the other options; out of scope for 34-02.
  **Measured:** 2026-12-29 at b41cf0ad with a throwaway `mix run` script.

- Four tests exceed the 60 s ExUnit limit on a heavily loaded machine
  status: open
  **What:** the bundle-task redaction property, one tier-sweep acceptance test, one tier-sweep exclusions test and the operator host's disposable-project reload test compile or read many beams. None is touched by this phase. All four pass with a longer limit, and the hosted run is their receipt at the normal one. No limit was changed.
  **Measured:** 2026-12-29 at a5a06390 with load averages of 75 to 130 from other projects on 18 cores.

## From 34-VERIFICATION.md (2026-12-29)

- The avoided-word scan does not read `data-confirm` or `phx-disable-with`, or `label` on `option`/`optgroup`; a numeric soft hyphen still splits a word.
- A Waiver for a state class the Screen does not require never goes stale, though the `generate_tests` doc says an unneeded Waiver fails.
