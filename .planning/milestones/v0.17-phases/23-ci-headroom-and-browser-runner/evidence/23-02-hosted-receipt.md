# 23-02 hosted receipt

status: merged
PR: 166 (squash-merged, pinned to the reviewed head), merge commit 6af9a318e30f207a02cfc56515b9703622349ad7
reviewed head: e4471d070686ff7d7b536d587ba5f6cc596238bb
exact-head run: https://github.com/szTheory/fablebook/actions/runs/48599650727 (pull_request, success, headSha equals the reviewed head)
comparison runs on main: https://github.com/szTheory/fablebook/actions/runs/48471425229 (push, before the refactor); https://github.com/szTheory/fablebook/actions/runs/48596402303 (PR 165 run, fresh baseline, not a main push)

## Step-log counts (full `gh run view --log`)

| Pattern | PR run | main run 48471425229 |
|---------|--------|----------------------|
| `vanilla host verification passed` | 1 (core 2) | 1 |
| `operator host production verification passed` | 2 (core 3, floor 3) | 2 |
| `no host checks for` | 5 (core 1, 4; floor 1, 2, 4) | 0 (the script did not exist yet) |

`bin/verify_hex_audit` printed "No retired or security advisory packages found" in the `security` job; the host-level `hex.audit` printed it on core 2 and core 3. The `dialyzer` job restored the PLT under the `bin/plt_key` key `plt-Linux-X64-0d8e4f1d2fbde0cd-834b46cad8ab8420` (cache hit). Floor setup prints VULNERABLE for the intentionally pinned floor lock (phoenix 1.8.17); it is informational, also present on main.

ci_shape_test: ran, success on all four core partitions. The name is in no log; the `ci-health` job that runs it alone was skipped on pull_request. Reason: the `core` step `mix ci --partitions 4` (ci.yml line 55) ends in `test --warnings-as-errors --include prod_guard --include release` over the whole suite (mix.exs `ci` alias), which includes `test/contract/ci_shape_test.exs` (present in the checkout).

## Timings (job start to finish, seconds)

| Job | PR run 48599650727 | main 48471425229 | PR 165 run 48596402303 |
|-----|-----|-----|-----|
| dialyzer | 35 | 28 | 202 |
| lint | 48 | 38 | 72 |
| security | 41 | 30 | 71 |
| core 1 / 2 / 3 / 4 | 143 / 266 / 282 / 187 | 126 / 241 / 276 / 183 | 209 / 269 / 400 / 257 |
| floor 1 / 2 / 3 / 4 | 176 / 233 / 293 / 299 | 140 / 187 / 291 / 273 | 182 / 229 / 364 / 285 |
| longest job | floor 4, 299 | floor 3, 291 | core 3, 400 |
| wall time (first start to last finish) | 348 | 298 | 442 |

## Conclusion

No job and no serial step was added; the three moved host/audit groups run as one script call inside existing steps. Against the pre-refactor main run the PR run is about 50 s slower in wall time and about 8 s slower on the longest job; the PR 165 run on the same hosted pool was 442 s wall, so run-to-run runner variance (about 150 s) exceeds the difference and one run per side cannot separate them. Dialyzer (PLT cache hit) and the longest job moved by 8 s or less. No safe CI improvement identified; coverage and gates unchanged.
