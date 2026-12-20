---
id: INT-20261219-05
date: 2026-12-19
source: Owner message in the Fablebook v0.18 milestone-start session
captured_by: Claude
context: The owner paused the v0.18 milestone start to check whether the project had drifted from its core purpose. Four lenses and a product inventory confirmed that the real Logistify content had not advanced since v0.11 and that v0.14 to v0.18 had all been enabling infrastructure. The owner chose to keep Chrome Asset Delivery as v0.18, with two tight phases, and to make the showcase the next milestone.
---

# Owner direction: keep v0.18 small, then return to the core showcase

> "I haven't checked this out in a while. I just want to make sure we're not doing like overly theoretical things that we're still on track with, like keeping in mind that the point of this was to kind of prove out by dogfooding with our sample, like demo fictitious company SaaS app scenarios that we can build out UIs that are high quality in an automated fashion. So basically, you know, all of that combined with obviously a Phoenix LiveView version of Storybook. I just want to make sure we're not losing track of like actually doing the core task because I don't really understand what we've been doing recently. I've kind of just been letting opengsd run wild."

> How should we course-correct v0.18? → "Keep asset delivery first"

Decision: v0.18 Chrome Asset Delivery stays, bounded to two phases and about five plans each. **v0.19 must be the Logistify Showcase and Design Canon**: a `design/` canon with the user-facing glossary, personas, jobs and DTCG tokens, and the Logistify operator and driver screen set with real happy, empty, error and boundary states plus the recovery Journey, cited to that canon and reviewed in the UI catalog. Placement and static render (CTAIN-05) follow the showcase, not before it.

The core task, restated by the owner: fictitious SaaS app scenarios whose UIs Fablebook helps build to a high quality in an automated fashion, in a Phoenix LiveView version of Storybook. Enabling infrastructure is justified only where it removes a real risk to that outcome; the product must show new, reviewable UI each milestone or the ratio is wrong.

This entry does not lower any gate, authorize a release, tag, publish or deployment, or change the v0.18 scope already confirmed.
