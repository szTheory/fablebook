# Phase 28 deferred items

Out-of-scope discoveries logged during execution. Not fixed in the discovering plan.

| Found in | File | Item | Reason deferred |
|----------|------|------|-----------------|
| 28-01 | `test/fablebook/catalog_test.exs` | "source provenance stays the same under distinct compile roots and rejects unsafe paths" asserts `function_exported?(Catalog, :relative_source, 2)` without loading `Fablebook.Catalog`. When this test runs first for a seed, the module is not loaded and the assertion is false. | Pre-existing flake in an untouched test; out of scope for the Story metadata plan. Observed at seeds 20 and 24; passes when another test loads the module first. |
