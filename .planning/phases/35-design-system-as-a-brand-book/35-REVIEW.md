---
phase: 35-design-system-as-a-brand-book
reviewed: 2026-12-29T14:13:11Z
depth: standard
files_reviewed: 21
files_reviewed_list:
  - README.md
  - assets/css/fablebook.css
  - assets/js/fablebook.js
  - hosts/operator/priv/static/assets/app.css
  - hosts/operator/storybook/catalog_artwork.ex
  - hosts/operator/test/catalog_ui_test.exs
  - hosts/operator/test/driver_app_test.exs
  - hosts/operator/test/journey_catalog_test.exs
  - hosts/operator/test/operator_browser_test.exs
  - lib/fablebook/book_live.ex
  - lib/fablebook/catalog.ex
  - lib/fablebook/catalog_components/foundations.ex
  - lib/fablebook/catalog_components/foundations/format.ex
  - lib/fablebook/catalog_components/foundations/look_book.ex
  - lib/fablebook/catalog_components/foundations/palette.ex
  - lib/fablebook/catalog_components/foundations/scale.ex
  - priv/static/fablebook.css
  - priv/static/fablebook.js
  - test/fablebook/catalog_look_book_test.exs
  - test/fablebook/foundations_palette_test.exs
  - test/fablebook/foundations_scale_test.exs
findings:
  critical: 0
  warning: 9
  info: 5
  total: 14
  necessity: 1
status: issues_found
---

# Phase 35: Code Review Report

**Reviewed:** 2026-12-29T14:13:11Z
**Depth:** standard
**Files Reviewed:** 21 (head `2fb1fc8`, `git diff origin/main...HEAD` without `.planning/`)
**Status:** issues_found

## Summary

I found no security defect, crash path or blocker for the pinned operator Book. The `look_book:`
values are trusted Book data, are escaped on output and are URL-encoded into the Canvas path.

Most warnings come from one pattern: the new Design system code is library code, but several parts
of it only hold for the pinned Logistify canon. With another valid canon the page can animate the
wrong motion, drop declared colors or percentages, or clip specimens and chips. The other warnings
are two keyboard and motion accessibility gaps and one set of states that cannot occur.

**Evidence.** The three new root test files and `test/contract/style_attr_test.exs` pass
(24 tests). WR-01 to WR-05 and WR-07 were reproduced or measured with throwaway probes (component
renders against edited canons, and headless Chromium). The host test suite and the `e2e` leg were
not run in this review (`not-run`). The two `priv/static` files are byte-identical to their sources.

**Already recorded, not recounted:** the three open items in `deferred-items.md`. The first one
(four of five plates take a Tab stop with no visible focus) is a WCAG 2.4.7 failure that ships
with this phase, so it deserves an explicit accept or fix decision.

## Warnings

### WR-01: The motion demo plays a hard-coded Logistify duration and curve while its caption states the canon's

**File:** `assets/css/fablebook.css:1993-2012`, `lib/fablebook/catalog_components/foundations/scale.ex:56-64,117-122`
**Issue:** The stylesheet fixes a 2000 ms loop with a 200 ms move and
`cubic-bezier(0.2, 0.7, 0.3, 1)`. The caption prints whatever `motion.duration.move` and
`motion.easing.enter` declare. With a canon declaring 600 ms and `0, 0, 1, 1`, the caption reads
"600 ms · cubic-bezier(0, 0, 1, 1) — appears and arrives" over a 200 ms demo with the Logistify
curve. The UI contract says the demo uses the declared values.
`foundations_scale_test.exs:53-70` only proves the match for the pinned canon.
**Fix:** Drive the timing from canon data without an inline style, for example with SVG
`<animate dur=... keySplines=...>` attributes plus a static twin shown under reduced motion
(`keySplines` only accepts values from 0 to 1). If the loop must stay CSS keyframes, render the
block at rest and drop "appears and arrives" whenever the canon values differ from the stylesheet's.

### WR-02: Color tokens outside the pinned names disappear, and the page can claim none are declared

**File:** `lib/fablebook/catalog_components/foundations/palette.ex:41,184-190,241-297`
**Issue:** Only `color.{light,dark,secondary}.*`, `color.signal.{signal,signal-deep}.{light,dark}`
and `color.status.*.{chip,text}-{light,dark}` are drawn. `color.signal.warning.light` or
`color.status.done.background` is silently dropped. The previous page listed every token under the
signal and status prefixes, so this part is a regression. A canon whose colors are all named
otherwise (`color.brand.primary`) renders "No color tokens are declared in this canon.", which is
false (that case also existed before this phase). ADR 0012 sets no such naming rule.
**Fix:** Collect every non-`contrast-pairs` color token that no group drew and show it as fields
under Supporting colors. Base the empty sentence on the token count, not on the drawn groups:

```elixir
drawn = MapSet.new(drawn_paths(gamuts, secondary, signals, statuses))

other =
  for token <- ordered,
      not String.starts_with?(token.path, "color.contrast-pairs."),
      not MapSet.member?(drawn, token.path),
      do: %{path: token.path, name: name(token.path, "color."), hex: color_hex(token), role: role(token)}
```

### WR-03: Shares that do not sum to 100 erase every declared percentage and still read as proportions

**File:** `lib/fablebook/catalog_components/foundations/palette.ex:8-9,46-48,161-170,317-322`
**Issue:** With Paper 70 and Card 29 the band draws two equal halves, the legend prints no share,
and `role/1` has already stripped the "About N% of a light screen" sentence, so the declared
numbers appear nowhere. The intro still says "Each band shows how much of a screen a color
carries." An author with a one-point typo gets a page that shows 50/50 and no warning. Related:
`About 4.5% of a light screen` does not match the integer-only pattern, so the remainder rule can
print a number the token does not declare.
**Fix:** Keep the contract's equal-segment fallback, but carry `kind` into the gamut. When it is
`:equal`, do not claim proportions (omit the second intro sentence) and keep the full
`$description` as the role. Parse decimal shares, comparing the sum with a small tolerance.

### WR-04: A type specimen declared in `rem` is clipped

**File:** `lib/fablebook/catalog_components/foundations.ex:363-364,368-369`
**Issue:** The token reader accepts `rem` font sizes, but `font_pixels/1` maps every non-`px` unit
to 16. A `3.5rem` display token renders 56px text in an SVG with `height="21"` and baseline 14.7,
so most of the specimen is cut off. The contract says no specimen is truncated.
**Fix:**

```elixir
defp font_pixels(%{"value" => value, "unit" => "px"}) when is_number(value), do: value
defp font_pixels(%{"value" => value, "unit" => "rem"}) when is_number(value), do: value * 16
defp font_pixels(_value), do: 16
```

### WR-05: Keyboard reveal cannot show a focused control when the Canvas frame is taller than the viewport

**File:** `assets/js/fablebook.js:77-82`
**Issue:** The handler calls `scrollIntoView({block: "nearest"})` on the whole frame, never on the
control. Plates are 408px and 520px tall and journey step frames at least 680px. In a synthetic
page with this handler, a focused button low in a 520px frame stayed off screen at 844×390
(landscape phone), and one in a 408px frame did at 320×256 (400% zoom). The shipped operator
plates do not show it, because their only tabbable controls sit near the top. The browser test
only covers a frame that fits. Separately, text fields match `:focus-visible` on mouse focus too,
so a click in a partly visible frame can move the page.
**Fix:** After revealing the frame, scroll the parent by whatever part of the control is still
outside it:

```js
const frame = window.frameElement;
frame.scrollIntoView({ block: "nearest" });
const control = event.target.getBoundingClientRect();
const top = frame.getBoundingClientRect().top + frame.clientTop + control.top;
const bottom = top + control.height;
if (top < 0) window.parent.scrollBy(0, top);
else if (bottom > window.parent.innerHeight) window.parent.scrollBy(0, bottom - window.parent.innerHeight);
```

### WR-06: The motion demo loops forever with no way to pause or stop it

**File:** `assets/css/fablebook.css:1993-1997`
**Issue:** The block starts by itself, reappears every 2 seconds without end and sits beside other
content. WCAG 2.2.2 (Level A) requires a pause, stop or hide control for such motion past 5
seconds. Honoring `prefers-reduced-motion` helps only people who have set it. The UI contract asks
for a loop that repeats, not one that never ends.
**Fix:** Use a finite count under 5 seconds, `animation: foundations-appear 2000ms 2;`. The block
rests visible afterwards. Update the pattern at `test/fablebook/foundations_scale_test.exs:58-59`.

### WR-07: Fixed 96px status chips and 72px spacing columns clip other canons' values

**File:** `lib/fablebook/catalog_components/foundations/palette.ex:124-141`, `assets/css/fablebook.css:1920-1922`, `lib/fablebook/catalog_components/foundations/scale.ex:31-34`
**Issue:** The status word is centered in a 96px SVG, so anything wider is cut at both ends
("Out for delivery" measures about 98px, "Awaiting collection" about 120px). Each spacing bar's
SVG is `width="100%"` of a 72px column, so a `space-4` of 96px draws as 72px under a caption that
says 96px, although the bars are meant to be 1:1.
**Fix:** Size both from the data with presentation attributes: chip width
`max(96, String.length(word) * 8 + 16)` for the `svg`, `rect` and text `x`; bar SVG width
`max(72, pixels)` with `.foundations-space-bar { flex: 0 0 auto; }`.

### WR-08: The library prints "Orange is artwork, never a status." for any signal color

**File:** `lib/fablebook/catalog_components/foundations/palette.ex:118`
**Issue:** The sentence appears whenever a canon declares `color.signal.signal.*` or
`signal-deep.*`. A canon with a blue signal is told its signal is orange. The sentence predates
this phase and was moved into the new module unchanged. The same class of leak remains in
`foundations.ex:23-30`, where specimen samples such as "Logistify" are keyed by generic token
paths.
**Fix:** Source the sentence from the Book or canon and print nothing when neither declares it, so
the operator page keeps the exact contract copy.

### WR-09: Impossible-state guard — contrast states the canon loader rules out

**File:** `lib/fablebook/catalog_components/foundations.ex:243-248,272-277,595,620-634`
**Category:** necessity
**Issue:** `Canon.load/1` always runs `Contrast.check/1` (`canon.ex:61`), which rejects a token set
with no contrast pairs (`contrast.ex:64-71`), a missing pair (`contrast.ex:102-112`), a missing
numeric annotation (`contrast.ex:208-221`) and a ratio below its minimum (`contrast.ex:180`). So
the empty sentence, the dropped-row filter, `Not stated`, the `nil` label clauses and a truthful
`Below minimum` cannot occur. The tests reach them only by editing the loaded struct. The UI
contract asks for these states, so removing them is a contract decision.
**Fix:** Either amend the contract and remove the branches, or record that they are kept for a
future non-strict loader (ADR 0024 waivers).

## Info

### IN-01: A passing pair can be marked "Below minimum"

**File:** `lib/fablebook/catalog_components/foundations.ex:609-621`
**Issue:** The mark compares the declared annotation, not the computed ratio. The loader allows
0.05 of drift, so a 4.54:1 pair declared as `4.4951` loads and renders "4.50:1 Below minimum"
beside "Minimum 4.5:1".
**Fix:** Derive the mark from `entry.ratio`; keep the annotation as the printed ratio.

### IN-02: Look book mistakes are silent or unspecific

**File:** `lib/fablebook/catalog_components/foundations/look_book.ex:17-24`, `lib/fablebook/catalog.ex:444,521-532`
**Issue:** A mistyped Scenario id removes the plate with no signal. The component can be any atom,
so a renamed module keeps being printed as provenance. A malformed entry returns the generic
`:invalid_attrs` message, which never names `look_book`.
**Fix:** Name the option in the error, and surface unresolved ids and unloadable component modules
as catalog warnings.

### IN-03: A Book without `look_book:` still shows an empty Look book section

**File:** `lib/fablebook/catalog_components/foundations/look_book.ex:37-44`
**Issue:** Such a Book reads "Each plate is a real Scenario from this Book." followed by "No
Scenarios are available for the look book.", although it has Scenarios and only declared no plates.
**Fix:** Omit the section when the option is absent or empty; keep the empty sentence for declared
plates that all fail to resolve.

### IN-04: "Look book" is not in the glossary

**File:** `lib/fablebook/catalog.ex:436`, `README.md:67`
**Issue:** The phase adds a public `look_book:` option and a page heading, and `GLOSSARY.md` (the
only source of vocabulary) defines neither "Look book" nor "plate".
**Fix:** Add both terms to `GLOSSARY.md`.

### IN-05: The inside-band label is drawn in ink on any wide segment

**File:** `lib/fablebook/catalog_components/foundations/palette.ex:212`
**Issue:** Every non-ink segment of 12% or more gets an ink label. The contract names Paper/Card
and Night/Panel only. A light scheme with a dark color at 20% gets unreadable text in the band
(the legend still carries the share).
**Fix:** Choose the label color by contrast against the segment, or label only when the ink passes
on it.

---

_Reviewed: 2026-12-29T14:13:11Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
