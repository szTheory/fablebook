# Fablebook Scenario Bundle

## Task

Review the rendered Scenario against its Contract.

## Situation

**Twelve shipments reassigned**

The dispatcher sees the bulk reassignment result and the source gaps.

## Contract

**Status: present.** Declared by `Fablebook.Render.operator_content/1`.

Renders the shared operator Scenario presentation fragment.

Attributes:

- `:scenario` (`:map`, required) — Compiled operator Scenario data used by the shared presentational fragment.

Declared slots: none.

## Rendered markup

```html
<div class="operator-preview" data-screen="bulk_reassignment"><main><article class="operator-content"><header class="preview-header"><p class="preview-brand">Logistify — dispatcher console</p><h1>Twelve shipments reassigned</h1><p class="status-word">Illustrative result</p></header><p class="preview-summary">The source flow reports 12 shipments reassigned after the bulk Reassign action.</p><dl class="record-facts"><div><dt>Bulk count</dt><dd>12 selected</dd></div><div><dt>Result</dt><dd>12 shipments reassigned</dd></div><div><dt>Shipment IDs listed in the bulk case</dt><dd>LGX-0417-DE, LGX-0398-FR</dd></div><div><dt>Other shipment identifiers</dt><dd>Not provided in source</dd></div><div><dt>Replacement driver</dt><dd>Not provided in source</dd></div></dl><section class="illustrative-actions" aria-label="Illustrative actions"><h2>Illustrative actions</h2><span class="illustrative-action">
          Illustrative: Reassign
        </span></section></article></main><footer class="illustrative-notice" role="contentinfo">
    The Logistify name is a fictional demo name and is not cleared for real-world use.
    Records and actions are illustrative; no live dispatch or external changes.
  </footer></div>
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
