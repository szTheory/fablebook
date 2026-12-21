# Phase 28 — UI Review

**Audited:** 2026-12-21
**Baseline:** `28-UI-SPEC.md` (approved 2026-12-20), extending the approved `27-UI-SPEC.md`
**Screenshots:** not captured — no operator dev server; `localhost:8080` is an unrelated Traefik dashboard, not the operator host. Phase 28 claims no browser pass; the operator harness lands in Phase 29.
**Interaction captures:** off (`workflow.ui_interaction_capture` is false)

Browser-only observations (`scrollWidth <= clientWidth`, row height, top-bar/rail geometry, font readiness, two-line note wrap) are **`not-run`**, per the UI-SPEC's own verification hooks.

---

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 4/4 | Exact source copy, language tags and notice footer; no generic labels. |
| 2. Visuals | 3/4 | Empty/error message blocks lack the header divider every other row has; state title equals the page title at 28px/600. |
| 3. Color | 4/4 | All new rules use existing `--lx-*` roles; signal hex absent; accent limited to the four declared uses. |
| 4. Typography | 4/4 | Exactly 12/13/22/28 and 400/600/700; 12px only uppercase 600 with 0.12em tracking. |
| 5. Spacing | 4/4 | Tokens plus documented geometry only; no arbitrary spacing. |
| 6. Experience Design | 3/4 | Full state and a11y coverage; pager enabled/disabled semantics conflict and the two-line wrap promise is unverified. |

**Overall: 22/24**

No BLOCKER findings. Two WARNING-level pillars: Visuals and Experience Design.

---

## Top 3 Priority Fixes

1. **Empty/error state blocks have no header divider** — the message row is the only table row without a `border-top`, so the header and the state block merge on the same Panel surface while data, skeleton and note rows are ruled. Add `border-top: 1px solid var(--lx-hairline)` to `.lx-row.lx-message-row` (`hosts/operator/priv/static/assets/app.css:589`) and assert it structurally in `dispatch_board_test.exs`. This restores a consistent state hierarchy across the three "no data" states.

2. **Pager semantics and wrap** — the visually enabled `Next` in `many` carries `aria-disabled="true"` (`hosts/operator/storybook/dispatch_board.ex:154-161`), so AT cannot distinguish it from the dashed disabled `Previous`; `.lx-pager` also lacks `flex-wrap: wrap` (`app.css:706-710`), so the count and buttons cannot wrap despite the responsive contract saying the pager "may wrap". Add `flex-wrap: wrap` and reconcile the contract: either omit `aria-disabled` on the enabled-looking pager button or give AT an accessible description that every pager control is inert in this static depiction.

3. **Contract/verification drift in the state tables** — the UI-SPEC's per-state "Data gridcells" column (`28-UI-SPEC.md:267-283`) says 28/7/8/8/14/7 for `many`/`boundary`/`long`/`failed`/`bulk_selected`/`bulk_done`, but the build renders 24/6/7/7/12/6 because the checkbox column is a decorative `aria-hidden` span (the `happy` row's 30 confirms six data gridcells per row). The "No 32px …" sentence (`28-UI-SPEC.md:79`) also contradicts the documented 32px skeleton row (`28-UI-SPEC.md:71`). Correct the UI-SPEC table and sentence, and either add a structural two-line wrap guard for `board_long` or record the wrap as `not-run` until the Phase 29 harness.

---

## Detailed Findings

### Pillar 1: Copywriting (4/4)

**No findings.** Every new string is the pinned source copy, verbatim.

- Empty: title `No shipments match these filters.`, body `Clear a filter or widen the dates.`, action `Clear filters` (`dispatch_board.ex:290-294`).
- Loading: `Loading` (`dispatch_board.ex:321`).
- Error: title `Could not load shipments.`, body `The board was last updated at 14:20 CET.`, action `Try again` (`dispatch_board.ex:342-347`).
- Long notes in source order: `Zustellfenster überschritten`, `Rückfrage beim Disponenten offen`, `Livraison reportée d’une heure`, `Destinataire prévenu` (`dispatch_board.ex:375-380`). German umlauts and the French curly apostrophe are preserved; order and `lang` tags are pinned by `dispatch_board_test.exs:518-546`.
- Many pager `1 to 50 of 1,284` (`dispatch_board.ex:408`); boundary pager `1,251 to 1,284 of 1,284` and cap `500 selected, the most at once.` (`:429-430`); bulk selected `12 selected` with `Reassign` / `Retry` / `Export` (`:485-491`); bulk done `12 shipments reassigned.` (`:519`); failed note `Nobody was at the dock.` with `Reassign` / `Try again` (`:455-459`); missing driver `Not provided` (`:612`).
- Fixed chrome copy (`Logistify`, `Dispatch board`, `/ Search shipments`, `J. Okafor`, `Today`, `Depot Hamburg`, `Status Any`, six column heads, four rail groups, four rail items) is unchanged (`dispatch_board.ex:27-43`), and the name-not-cleared notice renders exactly once in every state (`:187-190`; test `dispatch_board_test.exs:647-660`).
- Sentence case throughout; `Assigned` is the only new status word and uses the neutral chip (`dispatch_board.ex:610-613`); no exclamation marks, no `Oops`, no vague promises; no `workbench` / `variant` / `variation` / `sandbox` in the board surface.

### Pillar 2: Visuals (3/4)

**WARNING — missing divider between the header and the empty/error message block.**
`.lx-row.lx-message-row` (`app.css:589-592`) sets `padding: 0` but no `border-top`. Data rows (`app.css:466-472`), skeleton rows (`:638-641`) and note rows (`:650-655`) all carry a 1px Hairline top border. The table and `.lx-state` are both `var(--lx-panel)` (`app.css:443`, `:594-600`), so in `empty` and `error` the header row and the state block merge into one unruled surface. The `loading` state is ruled; `empty` and `error` are not. This is the one visible inconsistency across the nine new states.

**WARNING — state title and page title are the same visual weight.**
`.lx-state-title` is 28px/34px/600 (`app.css:602-610`), identical to `.lx-title` (`app.css:410-417`). On `empty` and `error` the user sees "Dispatch board" and "No shipments match these filters." at the same size and weight, so the page title no longer clearly outranks the state title. The UI-SPEC explicitly maps the state title to the Heading role, so this is contract-compliant, but it weakens the hierarchy the page title otherwise establishes.

**Passes.**
- Skeleton rows: five 32px rows, seven gridcells, 10px Hairline bars at 2px radius, no pulse (`dispatch_board.ex:104-117`; `app.css:638-648`).
- Note row: 36px minimum, two-column inner grid `minmax(0,1fr) auto`, 8px gap, 8px/12px padding, top Hairline (`app.css:650-662`); failed lead 13/600 Ink and two Steel 13/600 actions (`:664-687`); long notes at 88% stretch (`:689-704`).
- Pager: flex, 8px gap, 4px top margin, count 13px Secondary, 4px/12px buttons, dashed disabled state (`app.css:706-734`).
- Result bar reuses the bulk bar geometry with no buttons (`dispatch_board.ex:173-183`; `app.css:548-558`).
- Narrow-mode message and note rows keep their one-track layouts inside the four-track container query; the failed note collapses to one column below 560px (`app.css:748-781`).

**Minor.** The skeleton's first bar occupies the 20px checkbox track, reading as a placeholder checkbox. Acceptable, but worth a glance in the Phase 29 browser pass.

### Pillar 3: Color (4/4)

**No contract violations.** The new state rules introduce no new color role and no raw literal.

- Every new rule uses `var(--lx-*)`; the only color literals are inside the two declaration blocks (`app.css:268-325`). The test removes those blocks and asserts no hex remains (`dispatch_board_test.exs:347-356`).
- Signal `#F0501E` / `#FF6A3D` appears zero times in the board CSS or markup (grep; test `dispatch_board_test.exs:647-660`).
- Accent is limited to the four declared uses: selected checkbox fill and border (`app.css:485-488`), active rail 2px inset marker (`:397-401`), the 2px focus ring on focusable controls (`:584-587`), and the in-row action labels `Reassign` / `Try again` (`:678-687`). The empty/error action buttons and pager buttons use Ink with Control Edge, not Steel (`:620-636`, `:719-734`).
- The failed, delayed, delivered and neutral chip pairs are declared per scheme and the test asserts ≥ 4.5:1 in both (`dispatch_board_test.exs:358-371`). The declared state-title/body/action/bulk pairs use the same role values and remain above their minimums.
- The light and dark role blocks match the contract values (`app.css:268-325`); the 60/30/10 structure holds — Paper/Night dominates the board and main, Panel carries surfaces, Ink text, Hairline rules, Steel sparingly.

**Minor (not a defect):** `--lx-focus` is declared (`app.css:274`, `:312`) but never referenced. The bulk focus ring uses `var(--lx-bulk-text)` (`:584-587`) per the interaction contract, while the color table says `--lx-focus` is the bulk ring. Either remove the dead token or align the table.

### Pillar 4: Typography (4/4)

**No contract violations.** The board block uses exactly the declared four sizes and three weights.

- Size distribution in the board block: 12px ×2 (`.lx-head`, `.lx-rail-group`), 13px ×18, 22px ×1 (wordmark), 28px ×2 (`.lx-title`, `.lx-state-title`). No size below 12px.
- Weight distribution: 400 ×1 (`.lx-note-line`), 600 ×14, 700 ×1 (wordmark). No weight below 400.
- 12px appears only at weight 600, uppercase, tracking 0.12em (`app.css:375-383`, `:456-464`).
- State roles match the table: title 28/34 600 (`:602-610`); body 13/18 400 Secondary (`:612-618`); note lead 13/18 600 Ink (`:664-671`); long note 13/18 400 Ink at 88% (`:696-704`); pager count 13/18 400 Secondary (`:712-717`); result lead 13/600 bulk-text (`:560-564`).
- Ids in Red Hat Mono, nowrap with ellipsis (`:490-497`); windows at 88% stretch before ellipsis (`:505-510`); weights right-aligned with `tabular-nums` (`:512-515`).

**Minor (not a contract violation):** `.lx-pager-count` and `.lx-bulk-count` contain numbers but do not set `font-variant-numeric: tabular-nums`. The hard rule says "numeric cell", and these are not table cells; adding it is a cheap consistency win if the pager count ever changes in a live phase.

### Pillar 5: Spacing (4/4)

**No contract violations.** The new rules use the four `--lx-space-*` tokens plus only the documented geometry exceptions.

- State block: 16px padding, 8px gap (`app.css:594-600`).
- State action: 4px/12px padding, 1px border, 4px radius (`:620-631`); dashed disabled variant (`:633-636`).
- Skeleton row: 32px high, top Hairline (`:638-641`); skeleton bar 10px high, 2px radius (`:643-648`).
- Note row: 36px minimum, 8px/12px padding, top Hairline (`:650-655`); inner grid 8px gap (`:657-662`); long list 4px gap (`:689-694`).
- Pager: 8px gap, 4px top margin (`:706-710`); pager button 4px/12px, 1px border, 4px radius (`:719-729`); dashed disabled (`:731-734`).
- Result bar reuses the bulk bar geometry unchanged (`:548-558`).
- No arbitrary `[Npx]` or non-token spacing appears in the new rules.

**Contract inconsistency (documentation, not implementation):** `28-UI-SPEC.md:79` says "No 20px, 24px, 32px, 40px, 48px, 64px or 80px value appears in the new board states", but the same contract's exception table (`:71`) and state elements (`:293`) require a 32px skeleton row. The build uses 32px, following the explicit geometry. The blanket sentence should be corrected rather than the code.

**Minor:** `.lx-pager` does not set `flex-wrap: wrap`, so the count and two buttons cannot wrap at narrow widths even though the responsive contract says the pager "may wrap" (`28-UI-SPEC.md:325`). At the ≥496px floor the row likely fits, but the behaviour is unverified.

### Pillar 6: Experience Design (3/4)

**Passes.**
- All ten console cases render from one `board/1` template (`dispatch_board.ex:18-193`); the nine new Scenarios carry the exact data, order, scheme and citations (`:275-529`).
- State coverage is complete: `empty`, `loading`, `error`, `long`, `many`, `boundary`, `failed`, `bulk_selected`, `bulk_done` plus the light `happy` state.
- Pairwise identity-stripped SHA-256 proves no two operator Scenarios render alike, including the adjacent bulk states (`dispatch_board_test.exs:725-751`).
- Operator coverage reports `gaps == []`, `:one` waived, `persona-dispatcher` / `job-dispatcher` on every Scenario, and equal coverage under reversed order (`dispatch_board_test.exs:753-792`).
- Accessibility is present: `aria-busy="true"` only on the loading grid (`dispatch_board.ex:62`); five `aria-hidden` skeleton rows (`:104-117`); `role="alert"` only on the error block (`:342-347`); no live role on empty (`:290-294`); every new action is `type="button"` with `tabindex="-1"` and `aria-disabled="true"` (`:79-81`, `:129-137`, `:146-161`); the header row is retained in empty/loading/error; narrow-mode hiding is CSS-only with `clip-path`, not `display: none`; no motion, no inline style, no binding, no `raw/1`.
- No destructive action exists, so no confirmation is missing; the result bar is intentionally not a live region (`28-UI-SPEC.md:265`); the board has no LiveView bindings.

**WARNING — pager enabled/disabled semantics conflict.**
In `many`, the visually enabled `Next` renders with the solid `lx-pager-button` class but still carries `aria-disabled="true"` and `tabindex="-1"` (`dispatch_board.ex:154-161`; rendered markup confirmed). AT therefore hears `Next` as disabled, indistinguishable from the dashed disabled `Previous`. The UI-SPEC is internally conflicted: the state-by-state table says `Next` is enabled (`28-UI-SPEC.md:261`), while interaction rule 1 says every action control is inert with `aria-disabled="true"` (`:335-336`). The build follows rule 1. Resolve the contract and, if the static depiction should expose an enabled-looking control, give AT a way to tell the two pager states apart.

**WARNING — the two-line wrap promise is unenforced and unmeasured.**
The long-note lines are 13/18 at 88% (`app.css:696-704`), but there is no line clamp or max-height. "Each wrapping to at most two lines" (`28-UI-SPEC.md:225`, `:260`) is data- and browser-dependent and was not measured. Record it `not-run` until the Phase 29 harness, or add a structural guard.

**WARNING — the per-state gridcell table does not match the build.**
The UI-SPEC's "Data gridcells" column (`28-UI-SPEC.md:267-283`) states 28/7/8/8/14/7 for `many`/`boundary`/`long`/`failed`/`bulk_selected`/`bulk_done`. Direct rendering (MIX_ENV=test) gives 24/6/7/7/12/6. Each data row renders one decorative `aria-hidden` checkbox span plus six gridcells; the `happy` row's stated 30 confirms the six-per-row shape. The nine new-state counts in the table are one too high per row. This is a contract-table inconsistency, not a rendered defect, but a future test written to the table would fail. Correct the table to six data gridcells per row (plus the note row where present).

---

## Registry Safety

Not applicable. `components.json` is absent, the UI-SPEC declares `shadcn_initialized: false` and `Registry: none`, and the board uses host-owned Phoenix function components with no third-party registry blocks.

---

## Files Audited

- `hosts/operator/storybook/dispatch_board.ex`
- `hosts/operator/priv/static/assets/app.css`
- `hosts/operator/test/dispatch_board_test.exs`
- `hosts/operator/storybook/operator_book.ex`
- `hosts/operator/storybook/phase12_controls_demo.ex`
- `lib/fablebook/story.ex` (state-class set)
- `.planning/phases/28-citation-enforcement-and-operator-state-set/28-UI-SPEC.md`
- `.planning/phases/28-citation-enforcement-and-operator-state-set/28-CONTEXT.md`
- `.planning/phases/28-citation-enforcement-and-operator-state-set/28-01..05-SUMMARY.md`
- Rendered markup for all nine new scenarios via a direct `MIX_ENV=test` component render
- Test evidence: `cd hosts/operator && MIX_ENV=test mix test test/dispatch_board_test.exs --warnings-as-errors` → 37 passed
