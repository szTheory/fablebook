# Phase 30 deferred items

## Resolved: `.lx-driver` class collision between the driver root and the board column

- **Found during:** plan 30-02, while adding the signature and reason CSS.
- **Source:** `hosts/operator/priv/static/assets/app.css` defined `.lx-driver` as the driver screen root (container, `max-width: 440px`, border, radius, panel ground, Archivo), while the board uses `class="lx-driver"` for its Driver column header, cells and skeleton cells.
- **Effect:** the driver root rule also matched the board's Driver column cells, giving them the driver border, panel ground, `max-width` and font.
- **Resolution:** the driver root class was renamed to `.lx-driver-screen` in `app.css`, the three components and the driver tests; the board's `.lx-driver` cell class is unchanged. The board, conformance and operator host suites pass, and the driver suite passes.
- **Evidence:** `feat(30-02): rename the driver root class to avoid the board collision`.
