---
id: INT-20261205-07
date: 2026-12-05
source: Direct owner messages in the Fablebook v0.14 autonomous run conversation
captured_by: Claude
context: While Phase 16 of v0.14 waited on a long local full-suite run, the owner said CI must be much faster, local testing should be scoped to what changed, and low-value tests should be reviewed. After Claude said trimming tests would need an owner-signed decision, the owner replied that no authorization is needed and judgment is enough. The owner then asked for a pre-push check so mistakes are caught earlier.
---

# CI speed, scoped local testing, and judgment over gate ceremony

> "Why are they slow? Can we not make this more efficient? Like this should be low hanging fruit. If there's some tests that aren't earning their keep, you know, like it's pretty insane to take that long. And we shouldn't have to run the whole CI and especially locally, like we can run it remotely if we need to. We should only test what has changed. We can test what makes sense, but we don't have to test run the entire local CI every time. Like CI should be very, very fast. That's important. Like any tests that are low value, we should try to get the maximum coverage for the least amount of time. I don't know, are you running like property based or mutation testing locally or whatever? Because I feel like we should, if you are, I feel like we always want to just kind of do that to discover blind spots and gaps and then convert them into more deterministic, faster tests."

> "Yes, you can do it on your own. You can always use your own judgment. I do not have to authorize you to do this stuff. All this thing about the gates and stuff, like, just use your judgment call. This is not like life or death here. We're just trying to, you know, get the point of diminishing returns. Like, we don't want to be banging our head against a wall here."

> "Couldn't you do like, I don't want to be heavy handed with it, but couldn't you do like a get pre, pre push check or something, pre commit? I don't want to make it too restrictive, but that would make it even like shift left."

The owner wants fast CI. Local checks cover what changed and the hosted exact-head run is the full-suite receipt. Claude may remove, merge or replace tests and checks it judges low-value, keeping the most coverage for the least time, and may use property-based and mutation runs to find blind spots and turn them into faster deterministic tests. Claude decides without asking and stops at the point of diminishing returns. A light, skippable pre-push check shifts mistakes left. This entry is the owner-signed DECISION citation for that judgment. It grants no release, tag push, Hex publish, version bump or deployment authority and does not lift the INT-20261205-05 and INT-20261205-06 release boundaries.
