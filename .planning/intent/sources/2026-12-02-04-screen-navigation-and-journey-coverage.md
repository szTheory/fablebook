---
id: INT-20261202-04
date: 2026-12-02
source: Direct owner feedback on Phase 10 and the product review workflow, with a sidebar screenshot
captured_by: Codex
context: Corrects the Screen destination and describes the future Journey experience and quality review.
supersedes: INT-20261202-03 (only the interim Dispatcher Screen destination)
---

> “why when i click on http://127.0.0.1:43991/admin/dev/fablebook/book/operator/journey/dispatcher_recovery does it take me to a journey ?screen si different than journey.. did we not add the actual screen yet? also the sidebar looks like shit again for screens part... why is this so painful[Image #1]”

> “okay so whats next that u need feedback on, what did we build in this milestone i n my mind whenever we're building a journey we'd want to then kind of fractally fan out and capture all the screens, all the patterns/areas/primitives in the fablebook across all happy paths error cases and boundary conditions and making sure they all serve the jtbd/journey/user flow in question and that the user-facing domain language is non-ai-slop that it's all clear and makes sense to the jtbd/user flow/ user psychology and in domain language all consisten and serving the users goals etc and that it all liek the content hierarchy for it is clear the graphic design looks pro graphic designed that it follows brand book etc that it looks great and sanity checking that all the ui conventions are followed and that we're getting ever more consisrtency and value out of our design system/component library that we're building out”

> “also i would think for each of the journey screens, like it shoud be listed out step by step with a clear visual i guess you could say a screen but like the screen in a certain state so that at the top o you have a summary what is the journey/jtbd in question, a description of it (brief but clear) and all the steps listed out, then underneath it all the steps one by one with the name of the stepo like what it's doign and maybe a bit more detailed description below that step name, and then the screen showed”

Items under Screens open a Screen view in its own context. The active Book's Dispatcher Screen opens an existing authored Scenario in the Canvas and keeps the user in Screens when switching Scenarios.

The future Journey view should start with the job, a short description and an ordered step index. Each step has an action-oriented title, enough context to understand it, and the rendered Screen in the authored state. Trace the states and their Areas, Patterns and Primitives back to the job. Review coverage, terminology, usability, visual hierarchy, brand and component reuse. This is product direction for future scope.
