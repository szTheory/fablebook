---
id: INT-20261204-08
date: 2026-12-04
source: Claude Code session, owner message
captured_by: Claude
context: Owner is switching OpenGSD from Codex back to Claude for now, names the tier models and effort levels, and sets the project's default chat model. Supersedes the runtime choice in INT-20261029-06 for the time being; the owner switches between runtimes often.
---

> Verbatim.

codex to claude
---
switch us from codex to claude for now going forward with our opengsd work. them lmk what the model profile is so i can confirm. list the model profile at end also with effort levels made clear. i switch between codex/claude often but we're going to use CLAUDE for now. and yes u can commit the config change into git. use opengsd adaptive mode for claude for this project. use sonnet 5.5 medium as the default model for claude in general for this project (like not opengsd i mean just in general chat)
| GSD tier | Model             | Effort |
|----------|-------------------|--------|
| light    | claude-haiku-5-5  | xhigh  |
| standard | claude-sonnet-5-5 | medium |
| heavy    | claude-sonnet-5-5 | high   |

**Resolution:** Set `runtime` to `claude` in `.planning/config.json` and keep the `adaptive` model profile. Routing effort is `xhigh` for light, `medium` for standard and `high` for heavy. Under `adaptive` only `gsd-planner` and `gsd-debugger` resolve to the heavy (opus) tier, so `model_overrides` pins both to `sonnet`; the `model_profile_overrides.claude` map names the same models. The Codex tier overrides stay in place for the next switch. Project chat defaults (`claude-sonnet-5-5`, medium effort) live in the git-ignored `.claude/settings.json`.
