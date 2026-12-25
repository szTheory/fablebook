# The Storybook quality manual, reconciled with Fablebook

Source: `~/Documents/storybok-automation-process-ui-generic-prompt.txt` (INT-20261222-02).
This page is the sanity check the owner asked for: what the manual confirms, what it adds,
what does not map, and the order to build it in.

## What the manual is

A doctrine for treating a Storybook as the executable specification of a product. Every screen
gets a scenario for every situation a user can really be in; each scenario mounts the real page,
fakes only the network, and asserts what the user sees. The loop that compounds is:

> user's job → shared words → screen states → stories with assertions → bugs found → fix with
> the story as proof → a rule in CI so that kind of mistake cannot return.

Fablebook is the workbench this doctrine describes for Phoenix LiveView. Most of the manual is
therefore a description of Fablebook's own product direction, not a new direction.

## What Fablebook already embodies

| Manual idea | Fablebook |
|---|---|
| Five tiers plus docs | Primitives, Patterns, Areas, Screens, Journeys; Foundations holds tokens and canon. Docs is the one missing top tier. |
| Jobs, glossary, voice, personas, rules in the repo | Canon entry kinds `job`, `term`, `voice`, `tone`, `persona`, `twin`, `rule`, `section`, `journey`. |
| Glossary records the avoided word | `avoid` and `avoid_exceptions` on term entries; the Foundations table shows them. |
| The real page in the real app shell | The canvas is always an iframe through the host's pipeline and root layout (ADR 0003). |
| Pin the environment | URL view state already carries `vw`, `frame`, `scheme`, `theme`, `direction`, `locale`, `motion`, `zoom`, `twin` and `check`. |
| Cheap checks first, one required gate | Three workflows, one required gate, cheap lanes before browser lanes (ADR 0017). |
| Evidence, not prose | CI run links; `not-run` is never `pass` (ADR 0010). |
| Agents get the language and the rules | `CLAUDE.md`, the canon, the UI-SPEC, and the GSD gates. |
| A story names the situation | Scenario titles and state classes are declared and generated into tests. |

## What the manual confirms is already queued

- **The Docs surface** (INT-20261223-01, INT-20261223-04). Jobs and jobs-to-be-done first, then
  the domain language, rendered from machine-readable canon. The manual's section 3 and 4 put
  Docs at the top of the tier list, which is exactly the requested sidebar order.
- **Viewport presets, theme switch, left/right stepping** (INT-20261223-02). The URL plumbing
  already exists; the gap is the top-level control surface. The manual's named widths are
  phone 390, tablet 834, laptop 1280.

## What is genuinely new, and worth building

Ordered by user value per unit of effort.

1. **A viewing toolbar over the existing view state.** Viewport presets (phone 390, tablet 834,
   laptop 1280), light/dark/system, and left/right stepping through the current Story's
   Scenarios. This is INT-20261223-02; the plumbing is done, so this is mostly chrome, URL state
   and tests. It is the fastest way to make the manual's "review tool" and "agent context" jobs
   real.
2. **A state-coverage ratchet.** Every Screen declares loading, failure, empty and a phone width,
   or records a reasoned waiver. Fablebook already declares `state_classes`; the ratchet is a
   canon check plus a per-Book waiver list. This is the manual's section 6 and ratchet (b).
3. **An avoided-word lint.** Scan rendered scenario copy (text nodes plus `aria-label`, `title`,
   `placeholder`, `alt`, `value`) for each term's `avoid` words, ignoring `avoid_exceptions`, and
   fail when a file gains one. Baseline today's hits so the list can only shrink. This is the
   manual's section 3.5 and ratchet (f), and it makes the glossary executable.
4. **A known-bug scenario index.** A scenario can be tagged as failing today with a reason and a
   link; CI runs it, the Book shows it, and the fix deletes the tag. This is the manual's
   section 7.8 and keeps known bugs from becoming permanent.
5. **A real-extremes fixture per Book.** A declared `extremes` block (longest code, largest
   quantity, most rows, a Unicode name) that scenarios can use instead of tidy invented data.
   This is the manual's section 5.7.
6. **A Layout doc entry.** The manual's LAYOUT.md: the one component for each recurring need
   (page header, table, empty state, load error, confirm dialog) and the small-screen rules.
   Fablebook has the components; it has no canon entry that names them for agents. This is a
   `rule` or new `layout` entry, status `proposal` until the owner confirms it.
7. **A pinned test time zone.** Run the browser lane in a zone far from the team's, so date bugs
   surface as the wrong day. Small CI change; the manual's section 5.6.

## What does not map

- **MSW, Vitest browser mode, React props, Storybook tags and parameters.** These are React
  mechanics. Fablebook's equivalents are the host app's real render seam, the URL view state and
  the Story metadata.
- **Coverage percentage as a goal, fixed sleeps, longer timeouts.** The manual rejects these;
  Fablebook already does.
- **Mutation testing on every pull request.** `muex` stays a weekly lane (ADR 0017); the manual
  agrees it is not a PR gate.
- **"Every story asserts" as a Fablebook scenario rule.** Scenarios are presentational by design;
  the assertion lives in the host's generated scenario test and the host's own tests. The
  ratchet belongs at the host-test layer, not in the Scenario schema.

## Order

Finish the phase 31 owner review, then build the viewing toolbar and the Docs surface (both
already requested), then the state-coverage and avoided-word ratchets. The remaining items are
small enough to fold into the phase that touches their area.

The manual's own rollout rule applies: move to the next step when the current one holds, not on
a date.
