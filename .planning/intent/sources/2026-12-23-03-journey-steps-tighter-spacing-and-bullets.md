---
id: INT-20261223-03
date: 2026-12-23
source: Owner visual feedback while reviewing the phase 31 Journey detail at the exact head
captured_by: Claude
context: The owner reviewed the running catalog during the phase 31 owner review and gave direct visual feedback on the Recovery Journey detail.
---

# Owner visual feedback: Journey steps — tighter spacing, bullets

> "we dont need so much space betwen the "steps " int he journeys also do them bullet list instead o fnumberred... (visual feedbsack)"

Applied: the step list gap is 8 px (was 24 px) with 8 px top padding (was 16 px), and both the step index and the step list render as bullet lists without the explicit `{n}.` prefix. The number remains in each step's `journey-step-N` anchor id for deep links.
