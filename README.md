# Neovim Setup - 2026 (NERV // MAGI Evangelion Edition)

Built for competitive programming with an **Evangelion** palette, minimalist distraction-free coding chrome, the **TOKYO-3 Central Dogma // MAGI Consensus** start dashboard, and an on-demand **3-AI MAGI compilation animation** for CompetiTest.

## Features
- Support for LSP, formatters, and debuggers through Mason.
- Lazy.nvim plugin setup (zero extra dependencies for the Evangelion UI).
- CompetiTest integration with Competitive Companion for CP testcases.
- **3 built-in Evangelion colorschemes**:
  - `evangelion` — **EVA-01 Test Type × NERV Central Dogma** (default)
  - `evangelion-magi` — **Episode-13 MAGI Supercomputer CRT**
  - `evangelion-unit02` — **EVA-02 Production Model / Code: Beast**
- **Minimalist Coding UI**:
  - Quiet bottom statusline (mode pill, filename, git branch, diagnostics only when non-zero, `ft · lsp`, `line:col %`).
  - Top winbar is **off by default** (toggle anytime with `<leader>tw` / `:NervHUD`).
  - Clean `single` borders on floats, terminal, and completion popups, thin gutter diagnostic bars, and blank EOF lines.
- **MAGI 3-AI Deliberation Compiler (`<leader>scr`)**:
  - Runs CompetiTest's real compiler & testcase runner in the background while `MELCHIOR • 1`, `BALTHASAR • 2`, and `CASPER • 3` deliberate and lock in `APPROVED` / `DISPUTED` / `REJECTED` with synthesized 90s NERV terminal sound effects (`afplay`).
  - Stays open on the verdict screen: press `<CR>`/`<Space>` to open CompetiTest results UI, `q`/`<Esc>` to close back to code, or `m` to mute/unmute audio. (`<leader>cr` stays instant as usual.)

## Keymaps
- `<leader>scr` — CompetiTest compile & run **with MAGI 3-AI animation** (`:NervCompile`)
- `<leader>cr` — CompetiTest instant run (no animation)
- `<leader>te` — Switch to `evangelion` (EVA-01 Test Type)
- `<leader>tm` — Switch to `evangelion-magi` (MAGI CRT)
- `<leader>ta` — Switch to `evangelion-unit02` (EVA-02 Production Model)
- `<leader>tc` — Cycle Evangelion / MAGI modes (`:NervMode`)
- `<leader>tw` — Toggle minimal MAGI winbar (`:NervHUD`)
- `<leader>ts` — Open MAGI telemetry & controls overlay (`:NervStatus`)
- `<leader>tv` — Toggle MAGI sound effects (`:NervSound`)
- `<leader>tt` — Toggle transparency
- `<leader>th` — Open Themery live preview
- `<leader>h` — Return to MAGI dashboard
