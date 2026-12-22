# Phase 30 deferred items

## Pre-existing: `.lx-driver` class collision between the driver root and the board column

- **Found during:** plan 30-02, while adding the signature and reason CSS.
- **Source:** `hosts/operator/priv/static/assets/app.css` defines `.lx-driver` as the driver screen root (container, `max-width: 440px`, border, radius, panel ground, Archivo). The same stylesheet and `hosts/operator/storybook/dispatch_board.ex` use `class="lx-driver"` for the board's Driver column header, cells and skeleton cells.
- **Effect:** the driver root rule also matches the board's Driver column cells, giving them the driver border, panel ground, `max-width` and font. No test catches this because Phase 30 claims no browser pass.
- **Why not fixed here:** the fix requires renaming either the board column class or the driver root class, both pinned by the UI-SPEC and the existing tests. It is outside plan 30-02's files and is a Rule 4 decision.
- **Owner:** resolve before Phase 31's operator `e2e` leg, which renders both surfaces.
