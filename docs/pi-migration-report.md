# Neovim config — migration notes for the Pi 4

Source: `https://github.com/pacman314159/neovim_config` (branch `main`, HEAD `a8ef0d3`)
Tested on: Windows 11, **Neovim 0.11.4**, LuaJIT 2.1. Startup 200–372 ms.
Verified on the Pi at `a8ef0d3` — see §0.

This file lists what is broken or fragile *right now* and what to avoid when this
config is cloned onto the Pi. Read section 3 before running anything.

---

## 0. State of this Pi, measured (2026-11-28, HEAD `a8ef0d3`)

Checked over SSH on `pcm-rpi` (100.100.51.30), not inferred:

| check | result |
|---|---|
| OS | Debian/Raspberry Pi OS, kernel 6.18.50+rpt-rpi-v8, `aarch64` |
| Neovim | **v0.12.6** — config built on 0.11.4 loads clean on it |
| tree-sitter CLI | **0.25.10** — the version the pinned nvim-treesitter needs |
| node / npm | v20.19.2 / present |
| compilers | `gcc`, `g++` present |
| **python3** | present, but **`ipython` is MISSING** → iron.nvim cannot start a REPL |
| **LaTeX** | **`latexmk`, `pdflatex`, `biber` all MISSING** → `<leader>r` / `<leader>b` fail with ENOENT |
| **PDF viewer** | **`zathura`, `mupdf` both MISSING** → `<leader>m` has nothing to open with |
| **clipboard** | **`xclip` / `wl-copy` both MISSING** → `clipboard=unnamedplus` makes every yank warn |
| headless startup | **109–113 ms** over 3 runs (headless, i.e. without the dashboard) |
| repo | `~/.config/nvim`, clean, at `a8ef0d3` |

So §1's "prerequisites" are **not** all satisfied. Today the Pi can edit text
(LSP, treesitter, folds, leap) but **cannot run, build or view anything**.

### 0.1 Plugin drift — 22 of 31 plugins are NOT at their locked commit

`:Lazy install` was used at some point, so the Pi installed current `master`
instead of `lazy-lock.json`. Repo clean ≠ same code as the laptop. Locked vs
installed (first 8 chars):

```
alpha-nvim        4ba26e41 → 2b3cbcdd    nvim-treesitter   cf12346a → 42fc28ba
coc.nvim          cf787c35 → db6c23a1    nvim-ufo          ab3eb124 → d31e2a9f
indent-blankline  fbc6d882 → 005b5600    nvim-web-devicons 0dc0cfb0 → 6e51ca17
iron.nvim         412bda80 → 6d7732be    outline.nvim      6f95d46f → 6b62f73a
lazy.nvim         306a0552 → 6c3bda4a    plenary.nvim      74b06c6c → b9fd5226
leap.nvim         2f71549c → 07304103    tokyonight.nvim   cdc07ac7 → ca56e536
lualine.nvim      221ce6b2 → b8c23159    vim-floaterm      a5eceb4b → fd4bdd66
neovim/neovim     ff483051 → 72a04c40    vimtex            8787e6d0 → 2e1bbabe
noice.nvim        7bfd9424 → 0427460c    nvim (colors)     edefef77 → 5af93749
nui.nvim          10fc3618 → de740991    nvim-autopairs    3172f40c → 23320e75
nvim-transparent  792b1d6c → 8ac59883    nvim-tree.lua     d0b8d652 → e179ad2f
```

Two of those matter immediately:

- **`leap.nvim` is installed from `github.com/ggandor/leap.nvim`** (origin
  verified), i.e. the emptied repo, at `07304103`. It happens to load, but
  `:Lazy check` reports "Origin has changed", and any update resets it.
- **`nvim-treesitter` is at `42fc28ba`, not the pinned `cf12346a`.** Its
  installer flags differ, so §2.3's tree-sitter CLI rule applies to the *locked*
  version, not to what is installed here.

Fix with `:Lazy restore` (it re-clones when the origin changed — verified in
`lazy/manage/task/git.lua`, the `git.origin` task cleans and clones). Then
restart Neovim. Do not run `:Lazy update`.

`/bin/bash` on this box is fine; `\r` noise in SSH output comes from Windows.

---

## 1. Prerequisites (not optional)

| thing | why |
|---|---|
| **Neovim >= 0.11** | `vim.system`, `vim.uv`, `jumpoptions`, `vim.ui.open`. `apt install neovim` on Raspberry Pi OS is too old — use the release tarball / appimage / build from source. |
| `git`, `curl`, `unzip` | lazy.nvim bootstrap |
| `node` (LTS) + `npm` | **coc.nvim will not start without node** |
| `tree-sitter` CLI **0.25.x** | see §2.3 — 0.26/0.27 break parser installs |
| `gcc`/`g++` + `libstdc++` | treesitter parsers compile at runtime |
| `python3` + `ipython` | iron.nvim REPL |
| `latexmk`, `pdflatex`, `biber` | LaTeX project type |
| `zathura` or `mupdf` | PDF viewer on Linux (SumatraPDF is Windows-only) |
| `xclip` or `wl-clipboard` | `clipboard=unnamedplus` is set; without it every yank warns |

First boot after cloning:

```bash
git clone https://github.com/pacman314159/neovim_config.git ~/.config/nvim
nvim                     # lazy installs plugins
:Lazy restore            # then pin exactly to lazy-lock.json
```

---

## 2. Known issues present today

### 2.1 leap.nvim — repo was emptied upstream
`ggandor/leap.nvim` on GitHub was wiped (`4200599 nuke it from orbit`); the repo
is now only a README pointing at Codeberg. The spec therefore uses:

```
https://codeberg.org/andyg/leap.nvim   -- lua/plugins/editor.lua:84
lock: 2f71549c519d8c047b3e3fd3c42261a6981998bc
```

The Codeberg version is **v2** and removed `create_default_mappings()`.
`plugins/editor.lua` binds the plugin's own `<Plug>` mappings directly
(`s` → `<Plug>(leap)`, `S` → `<Plug>(leap-from-window)`). Do not re-add
`require("leap").setup{...}` / `create_default_mappings` — they no longer exist
or are deprecated aliases. Old good commit for the old API: `3c49d30`.

Also: leap is currently the **slowest plugin to load (≈1033 ms)** despite being
`VeryLazy`. Expect worse on a Pi 4; if startup hurts, move it to `keys = { "s", "S" }`.

### 2.2 iron.nvim — a Windows-only patch lives in the repo
`patches/iron.nvim-windows.patch` is a **record only — never apply it on Linux.**
It disables the deferred Enter, removes a duplicated cursor jump and joins the
`chansend` payload for Windows ipython. Upstream `412bda8` already does the
important part itself:

```lua
if is_windows() then vim.fn.chansend(meta.job, table.concat(dt, "\r"))
else vim.fn.chansend(meta.job, dt) end
```

Still **not** upstream (test with `<leader>sc` on a `.py` file, watch for the
code running twice or extra blank lines):
- `lua/iron/core.lua` ≈ line 282: `vim.defer_fn(..., 150)` sends an extra Enter.
- `lua/iron/lowlevel.lua`: cursor is jumped to the last line twice before sending.

If those misbehave, port just those two hunks to the current upstream file —
do not `git apply` the whole patch.

### 2.3 nvim-treesitter needs tree-sitter CLI 0.25.x
`lazy-lock.json` pins nvim-treesitter at `cf12346` (master). That revision still
passes `--no-bindings` to the CLI. tree-sitter **0.26/0.27 removed that flag**, so
`:TSInstall` dies with an "unrecognized option" error.

```bash
npm i -g tree-sitter-cli@0.25.10     # or cargo install --version ^0.25
```

Related traps:
- `:TSUpdate` / `:TSInstall` only exist after the plugin is loaded. It is lazy on
  `BufReadPre`, so on an empty buffer run `:Lazy load nvim-treesitter` first.
- The spec has `build = ":TSUpdate"`. On first install this compiles every parser
  headless; on a Pi that can look like a hang. Either wait it out or comment out
  `build` and install parsers one by one.
- `auto_install = false` is deliberate: parsers are explicit (`ensure_installed`
  list in `lua/plugins/editor.lua`).

### 2.4 Do not run a blind `:Lazy update`
That is exactly how leap.nvim got wiped (upstream deleted its own code and
`:Lazy update` happily checked it out). Rules:

1. `:Lazy check` first, read the list.
2. Update plugins in small groups, start nvim, look for errors.
3. **Commit `lazy-lock.json` after every update** — otherwise the Pi installs
   different code than this machine.
4. If a plugin "disappears", pin its last good commit: `{ "o/r", commit = "abc1234" }`.

### 2.5 Quitting Neovim during `<leader>r` corrupts the PDF
`<leader>r` runs `pdflatex` through `vim.system` as a child of Neovim; quitting
kills the child mid-write and leaves a **0-byte PDF** (this already happened once
to `report_oisp.pdf`). `<leader>m` now refuses to open an empty PDF and tells you
to rebuild. Use `<leader>b` for real builds — it runs in a visible floaterm.

### 2.6 `<leader>r` waits 300 ms before firing
Not a bug: coc binds `<leader>rn` (rename symbol, `lua/plugins/lsp.lua:13`), so
`<leader>r` has to wait `timeoutlen=300` to see whether an `n` follows. Lowering
`timeoutlen` speeds it up but makes every leader sequence twitchy.

### 2.7 Project type is per-session
`vim.g.project_type` is a runtime variable, not persisted. `.tex` is detected
automatically, but **C / C++ / Python / PlatformIO require `:SelectProjectType`
in every new session.** Do not treat "No project type selected" as a bug.

---

## 3. Windows-only code that will fail on Linux

Fix these in the same commit as the port, not later.

| file | what |
|---|---|
| `lua/plugins/latex.lua:12` | vimtex `general` viewer → `$LOCALAPPDATA/SumatraPDF/SumatraPDF.exe`. Use `vim.g.vimtex_view_method = "zathura"` (or `"mupdf"`, or `general` + `zathura`). |
| `lua/project_setup/latex.lua:175` | build runs `pwsh|powershell -File build.ps1`. Needs `bash build.sh` on the Pi. |
| `lua/project_setup/latex.lua:214` | `open()` hardcodes SumatraPDF. Falls back to `vim.ui.open` (xdg-open) when missing — works, but set a real viewer. |
| `build.ps1` (`$src` / `$doc`) | `latex.lua` **parses the PowerShell script** for root/source/output name. Without it, detection falls back to `main.tex` or the `.tex` that declares `\documentclass` — that works, but the versioned archive (`versions\NNN_*.pdf`) is lost. Write an equivalent `build.sh` and teach `latex.lua` to read it. |
| `lua/project_setup/conventional.lua` | emits `g++ *.cpp -o x.exe`, `gcc *.c -o x.exe`, runs `& x.exe`. On Linux: drop `.exe` and the `&`, use `./x`. |
| `lua/plugins/ui.lua:6-11` | dashboard opens `D:/`, `D:/PACMAIN`, `D:/OneDrive_MSFT/Univ`, `Documents/WindowsPowerShell/...ps1`. |
| `lua/plugins/ui.lua:245` | `vim.g.floaterm_shell = "powershell.exe"` → `"bash"` or `$SHELL`. |
| `coc-settings.json` | `clangd.exe`, `arduino-language-server.exe`, `arduino-cli.exe`, `~\\AppData\\Local\\nvim\\snippets`, `--query-driver=C:\\Users\\...`. Rewrite paths / drop the arduino block on the Pi. |
| `lua/config/options.lua:32` | `clipboard=unnamedplus` needs xclip/wl-clipboard present, else yanks warn. |

PlatformIO (`lua/project_setup/platformio/`) itself is cross-platform; only the
serial port names differ (`COM5` → `/dev/ttyUSB0`).

---

## 4. Do not "fix" these keymaps — they are deliberate

The owner restored them by hand twice; they shadow core Vim on purpose.

| key | becomes | what it kills |
|---|---|---|
| `q` | `zz` (re-centre) | macro recording (`qq`) |
| `t` | `za` (toggle fold) | `t`-motion (till char) |
| `J` / `K` | `13j` / `13k` | `J` join lines / `K` keywordprg |
| `<C-]>` / `<C-[>` | next / previous tab | tag jump |
| `<A-j>` / `<A-k>` | `<C-d>zz` / `<C-u>zz` | — |

Leader is `<Space>`; `<leader>r`/`b`/`m` = compile/build/open,
`<leader>ftn`/`ftc` = new/close floaterm, `<C-\>` toggles floaterm.

---

## 5. Pi 4 performance reality check

Measured on this Pi: **109–113 ms** headless startup (3 runs), and ~338 ms with
the TUI/dashboard. That is *faster* than the Windows laptop (200–372 ms), so the
"Pi 4 is too slow for this config" worry is unfounded — keep the config as is.
The heaviest pieces remain `coc.nvim` (a node process, ~150 MB RAM) and
`leap.nvim`. Only touch them if RAM, not latency, becomes the problem.

---

## 6. Checklist on this Pi (partly done already)

Done: repo cloned, Neovim 0.12.6, tree-sitter CLI 0.25.10, node, compilers.

Still to do, in this order:

1. `:Lazy restore` → 22 plugins move to their locked commits (§0.1), then restart.
2. Install what is missing (no LaTeX/REPL/viewer today):
   ```bash
   sudo apt install ipython3 zathura latexmk texlive-latex-extra texlive-bibtex-extra xclip
   ```
3. Fix §3 paths in one commit (SumatraPDF → zathura, `powershell.exe` → `bash`,
   `D:/...` dashboard paths, `coc-settings.json`, `.exe` in `conventional.lua`).
4. Provide a `build.sh` per LaTeX project, or accept that `<leader>b` will not
   find `build.ps1` and `<leader>r`/`<leader>m` become the only working keys.
5. Open a `.lua` file → highlighting must appear; if not,
   `:Lazy load nvim-treesitter` + `:TSInstall lua`.
6. Open a `.py` file → `<leader>rr` must start ipython; `<leader>sc` must send once
   (watch for double-execution, §2.2).
7. Open a `.tex` file → `<leader>r` compiles, `<leader>m` opens the PDF in zathura.
8. Commit the lockfile if anything moved.
