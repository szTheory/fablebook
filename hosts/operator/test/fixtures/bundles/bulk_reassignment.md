# Fablebook Scenario Bundle

## Task

Review the rendered Scenario against its Contract.

## Situation

**Twelve shipments reassigned**

The dispatcher sees the bulk reassignment result.

## Contract

**Status: present.** Declared by `Fablebook.Render.operator_content/1`.

Renders the shared operator Scenario presentation fragment.

Attributes:

- `:scenario` (`:map`, required) — Compiled operator Scenario data used by the shared presentational fragment.

Declared slots: none.

## Rendered markup

```html
<div class="operator-preview" data-screen="bulk_reassignment"><main><article class="operator-content"><header class="preview-header"><p class="preview-brand">Logistify — dispatcher console</p><h1>Twelve shipments reassigned</h1><p class="status-word" data-tone="neutral">
          Assigned
        </p></header><p class="preview-summary">12 shipments reassigned.</p><dl class="record-facts"><div><dt>Action</dt><dd>Reassign</dd></div><div><dt>Selected</dt><dd>12 selected</dd></div><div><dt>Shipments</dt><dd>LGX-0417-DE, LGX-0398-FR</dd></div></dl></article></main></div>
```

## Citations

| Kind | Id |
| --- | --- |
| persona | `persona-dispatcher` |
| job | `job-dispatcher` |

## Checks

- Capture: no-browser
- Uncaptured and stale evidence: not-run
- Browser checks: not-run
- Reproducibility checks: not-run
