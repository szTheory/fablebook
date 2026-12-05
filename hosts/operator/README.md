# Local operator host

This host opens the fixed, compiled Logistify operator Book in Fablebook's UI
catalog and same-origin Canvas. A Book is one catalog; “Books” is the sidebar
collection label. The records and action labels are illustrative;
it has no logistics backend, persistence, or external writes.

The host is a development/test fixture. Its server binds to loopback and is
disabled unless `FABLEBOOK_OPERATOR_SERVER=1` is set. No Node installation is
required.

## Prepare

From the repository root, fetch the exact public source pins. Cached commits
are reused without network access:

```sh
bin/fetch_brand_sources
bin/verify_logistify_source --check-pinned
```

Install and audit the isolated development host lock:

```sh
cd hosts/operator
MIX_ENV=dev mix deps.get --check-locked
MIX_ENV=dev mix compile --warnings-as-errors
MIX_ENV=dev mix hex.audit
```

## Start

From the repository root, choose an unused loopback port. The default is 4002;
the example uses 4003 for environments where 4002 is already occupied:

```sh
cd hosts/operator
port="${FABLEBOOK_OPERATOR_PORT:-4003}"
runtime_dir="../../_build/operator_host"
mkdir -p "$runtime_dir"
log_file="$runtime_dir/dev.log"
pid_file="$runtime_dir/dev.pid"

nohup env \
  FABLEBOOK_OPERATOR_SERVER=1 \
  FABLEBOOK_OPERATOR_PORT="$port" \
  MIX_ENV=dev \
  mix run --no-halt \
  > "$log_file" 2>&1 < /dev/null &
host_pid=$!
printf '%s\n' "$host_pid" > "$pid_file"
```

Confirm that the recorded process owns the selected loopback listener and
runs from this operator host checkout:

```sh
listener_pid=$(lsof -nP -iTCP:"$port" -sTCP:LISTEN -t)
lsof -a -p "$listener_pid" -d cwd
curl --fail --silent --show-error "http://127.0.0.1:$port/admin/dev/fablebook"
```

Open the UI catalog at `http://127.0.0.1:$port/admin/dev/fablebook`. It opens
the first Scenario in the main Canvas. The sidebar starts with the current Book
title and lists Journeys, Screens, Areas, Patterns, and Primitives. The Book
title and breadcrumb open the Book overview. The Journeys link and breadcrumb
open the Journeys listing. Dispatcher recovery shows the five sourced Journey
steps. Two steps render authored states and three indicate missing previews.
A Scenario query on the Journey links to its matching step.
Selecting Dispatcher under Screens opens its Screen with the first authored
Scenario in the Canvas. Both authored state choices are shown with their own
descriptions. The state picker stays on
`/admin/dev/fablebook/book/operator/screen/dispatcher_screen`. On narrow screens, Browse opens the collapsed
navigation. On desktop, the full sidebar is always visible. The selected sidebar item has a bookmark
marker, and the main panel and Canvas document are white. The Home route is
`/`; the Book's default URL is
`/admin/dev/fablebook/book/operator`. The stable Scenario URLs are:

- `/admin/dev/fablebook/book/operator/journey/dispatcher_recovery?scenario=failed_shipment`
- `/admin/dev/fablebook/book/operator/journey/dispatcher_recovery?scenario=bulk_reassignment`

The Journey overview URL is
`/admin/dev/fablebook/book/operator/journey/dispatcher_recovery`.

The authored Scenario data and pinned manifest retain exact source citations;
the Canvas omits the raw source path and JSON Pointer list.

The pinned Logistify source is cached at
`../../.cache/brand_sources/logistify-brand`. Its manifest names the repository,
tag, commit, and source file. Missing shipment IDs, board membership, and the
replacement driver's name remain labeled as unavailable in that source.

## Generate a Scenario bundle

After checking the pinned source from the repository root, generate a bundle
for any compiled Scenario from `hosts/operator`:

```sh
cd hosts/operator
MIX_ENV=dev mix fablebook.bundle operator/dispatcher_recovery/failed_shipment --out ../../_build/operator_host/bundles/failed-shipment
```

The selector is `book/story/scenario`, compared exactly against the compiled
catalog. The command is Fablebook's own `mix fablebook.bundle`; it runs only in
development and test and renders without starting this application, so a
Scenario whose components need a running endpoint fails with a typed
`:render_failed` error instead of a bundle.

This host names `_build/operator_host/bundles/` as its approved root, so
`--out` must name a directory below it. Without `--out` the default
destination is under `hosts/operator`, outside that root, and the command
refuses it; pass `--out` here. A relative `--out` path is resolved from the
current working directory.

The command writes `BUNDLE.md` and `bundle.json`. The Markdown file is for a
person or coding agent to read; the JSON file contains the same task, Scenario,
Contract, rendered markup, citations, and check states for tools. Both files
are labelled `no-browser` and every browser check is `not-run` because the
command does not launch a browser. Paths, environment values, secrets, and
tokens are redacted before anything is written. The failed-shipment Scenario
also carries its pinned source evidence; `bulk_reassignment` is a generic
bundle with no provider evidence.

An existing destination is accepted only when it contains the same two files
with identical bytes. If the Scenario or its source-backed content changes,
choose another approved destination or review and remove the old artifact
yourself before running the command again.

## Fablebook UI assets

The unchanged Fablebook wordmark and licensed Schibsted Grotesk font come from
the public `fablebook-brand` repository, tag `v2.1`, commit
`b2e3441218f9d62f857ab9ff7b4b62fdc320078c` (the pin in
`brand_sources.lock.json`). The full repository remains in the ignored source
cache; only these files are copied into the host:

| Local file | Source path | SHA-256 |
|---|---|---|
| `priv/static/assets/brand/fablebook-lockup-small-light.svg` | `assets/logo/fablebook-lockup-small-light.svg` | `7b70cc93c4eb4c468911fdb74c04888eb41441160e935c3fd921659639359096` |
| `priv/static/assets/fonts/SchibstedGrotesk-Variable.ttf` | `assets/fonts/variable/SchibstedGrotesk[wght].ttf` | `6ceeadf6be8e1fd7687011c7fa38ed0edd1abe967a0b73d97caec183552e823d` |
| `priv/static/assets/fonts/OFL-SchibstedGrotesk.txt` | `assets/fonts/OFL-SchibstedGrotesk.txt` | `3b4f3063b6ac7c1e403e2c4a5e8ef3a58190ff83ed7b15af66511858699139ce` |

The font's OFL license is included beside the font. The UI follows the pinned
neutral Paper, Card, Ink and Hairline palette; the selected Scenario uses a
Paper tint and complete outline, and Logistify styling stays inside the Canvas.

## Stop

Stop only the PID recorded by the start command:

```sh
host_pid=$(cat ../../_build/operator_host/dev.pid)
kill -TERM "$host_pid"
rm ../../_build/operator_host/dev.pid
```

The log remains at `../../_build/operator_host/dev.log`. Do not use a broad
process-name kill; if the saved PID is missing or stale, inspect the listener
on the selected port before taking any action.
