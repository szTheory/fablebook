# Storybook 11 UI baseline for the Fablebook shell

Source: INT-20261222-03. The owner asked for recent Storybook 11 screenshots to be the baseline
for Fablebook's own app shell, canvas controls and baseline feature, adapted to Fablebook's brand
and style. This page records the anatomy to borrow from, not a pixel copy.

## Storybook 11 anatomy (from the 11 docs)

- **Shell regions.** A sidebar, a preview area, and a tabbed addon panel below the canvas. On
  desktop the regions are resizable and remember their sizes; on mobile the sidebar becomes a
  temporary navigation drawer.
- **Sidebar.** Three areas: search, the story explorer, and a testing widget at the bottom. The
  explorer is a tree with loading, auth, error, empty and ready states, branch expansion and
  search-driven navigation.
- **Toolbar.** One slim bar above the canvas. Canvas tools in page order: Zoom, Background,
  Grid, Measure, Outline, Viewport. Manager controls also live there: addon-panel toggle,
  navigation toggle, remount, open-in-editor, isolation and share.
- **Canvas.** An isolated preview iframe. The toolbar changes how the story renders; the addon
  panel sits below it.
- **Addon panel.** Tabbed: Controls, Actions, Interactions, Accessibility, Visual Tests. It is
  the place for metadata and controls, not a permanent right column.
- **Keyboard.** F6 / Shift+F6 move between the sidebar, toolbar, preview and addons panel.

## What Fablebook borrows

- A slim toolbar above the canvas, not a stack of cards. Story title on the left; compact
  viewport, theme and stepping controls on the right.
- The current Story's Scenarios as a compact explorer list, not a card grid above the canvas.
- The Attrs/Controls inspector as a collapsible panel below the canvas, closed by default, not a
  permanent right column.
- The canvas as the dominant region, with the page title, breadcrumbs and description reduced to
  one quiet line.
- Storybook's own restraint: small controls, one accent, no decorative cards.

## What Fablebook keeps

- Its own chrome tokens: ink on neutral, the `fb-` OKLCH scale, Archivo and Red Hat Mono.
- The canon rules: source-verbatim copy, no invented data, orange is artwork.
- The sidebar order the owner asked for: Docs, User flows, Screens, Areas, Patterns, Primitives.
- The URL view state that already exists (`vw`, `frame`, `scheme`, `theme`, `motion`, `zoom`,
  `twin`, `check`).

## The owner's specific complaints

- The buttons at the top of the dispatch board Scenario page are too bulky and overdone.
- The attributes column is not needed on the default view.
- The surface should be lightweight and focused on the canvas content.
