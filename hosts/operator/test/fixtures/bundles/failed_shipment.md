# Fablebook Scenario Bundle

## Task

Review the fixed failed-shipment Scenario and trace its source-backed facts.

## Situation

**A failed shipment**

A failed driver stop reaches the dispatcher, who sees the shipment as Failed.

Authored framing; supporting evidence: `/flows/1`, `/cases/9`.

## Contract

**Status: present.** Declared by `Fablebook.Render.operator_content/1`.

Renders the shared operator Scenario presentation fragment.

Attributes:

- `:scenario` (`:map`, required) — Compiled operator Scenario data used by the shared presentational fragment.

Declared slots: none.

## Rendered markup

```html
<div class="operator-preview" data-screen="failed_shipment"><main><article class="operator-content"><header class="preview-header"><p class="preview-brand">Logistify — dispatcher console</p><h1>A failed shipment</h1><p class="status-word">Failed</p></header><p class="preview-summary">Nobody was at the dock.</p><dl class="record-facts"><div><dt>Shipment</dt><dd>LGX-0417-DE</dd></div><div><dt>Route</dt><dd>Hamburg to Lyon</dd></div><div><dt>Driver before reassignment</dt><dd>M. Keller</dd></div><div><dt>Failure reported</dt><dd>2026-11-10 14:20 +01:00</dd></div></dl><section class="illustrative-actions" aria-label="Illustrative actions"><h2>Illustrative actions</h2><span class="illustrative-action">
          Illustrative: Reassign
        </span><span class="illustrative-action">
          Illustrative: Try again
        </span></section></article></main><footer class="illustrative-notice" role="contentinfo">
    The Logistify name is a fictional demo name and is not cleared for real-world use.
    Records and actions are illustrative; no live dispatch or external changes.
  </footer></div>
```

## Source evidence

Public source: `https://github.com/szTheory/logistify-brand` at tag `v1.0` (revision `6189eb2f013496644ece948f287d69a6695c1156`).

| Claim | Repository path | JSON Pointer |
| --- | --- | --- |
| The source journey from a failed driver stop through the dispatcher failure, bulk selection, and reassignment outcome; the Book uses only the dispatcher states. | `records/logistify/logistify-records.json` | `/flows/1` |
| The failed-shipment operator case and its cited source copy keys. | `records/logistify/logistify-records.json` | `/cases/9` |
| The focal failed shipment record used by the operator states. | `records/logistify/logistify-records.json` | `/shipments/0` |
| The source driver identity for the focal shipment's pre-reassignment state. | `records/logistify/logistify-records.json` | `/drivers/0` |
| The failed delivery event and source reason for the focal shipment. | `records/logistify/logistify-records.json` | `/events/2` |
| The source failed-shipment explanation. | `records/logistify/logistify-records.json` | `/copy/console-failed-note` |
| The source failed-shipment reassignment action label. | `records/logistify/logistify-records.json` | `/copy/console-failed-reassign` |
| The source failed-shipment retry action label. | `records/logistify/logistify-records.json` | `/copy/console-failed-retry` |

The Logistify name is a fictional demo name and is not cleared for real-world use. Records and actions are illustrative.

## Checks

- Pinned source verification: pass
- Uncaptured and stale evidence: not-run
- Browser checks: not-run
- Reproducibility checks: not-run
