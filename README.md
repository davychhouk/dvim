# dvim

A Neovim configuration built with Snacks.nvim and lazy.nvim.

Background and motivation: [My Neovim Journey](https://davychhouk.cc/blog/my-neovim-journey).

<img width="3021" height="1894" alt="image" src="https://github.com/user-attachments/assets/203e21a7-c2c3-41ab-828b-b50725f4d635" />

## Adoption

Clone into your Neovim config directory:

```sh
git clone https://github.com/davychhouk/dvim ~/.config/nvim
```

Or use the repository as a source input in a Nix flake (consumed by [nixdots](https://github.com/davychhouk/nixdots) / [macdots](https://github.com/davychhouk/macdots)):

```nix
inputs.dvim = {
  url = "github:davychhouk/dvim";
  flake = false;
};
```

On first launch, lazy.nvim installs the plugins and nvim-treesitter installs the configured parsers. Run `:checkhealth dvim` to check required tools and see which optional integrations are available. Use `:checkhealth` for the full plugin report.

## Requirements

**Required:**

| Tool                                                          | Purpose                                |
| ------------------------------------------------------------- | -------------------------------------- |
| Neovim >= 0.12                                                | Runtime                                |
| git                                                           | lazy.nvim bootstrap                    |
| curl, tar, gzip, unzip                                        | Parser and Mason downloads             |
| [ripgrep](https://github.com/BurntSushi/ripgrep)              | Grep picker (`rg`)                     |
| [fd](https://github.com/sharkdp/fd)                           | File finder (`fd` or `fdfind`)         |
| [lazygit](https://github.com/jesseduffield/lazygit)           | Git TUI (snacks integration)           |
| [tree-sitter CLI](https://github.com/tree-sitter/tree-sitter) | Treesitter parser compilation          |
| make + C/C++ compiler (`cc` and `c++`)                        | LuaSnip jsregexp + neorg parser builds |
| A [Nerd Font](https://www.nerdfonts.com)                      | Icons                                  |

**Optional:**

| Tool                                                | Purpose                                                         |
| --------------------------------------------------- | --------------------------------------------------------------- |
| [delta](https://github.com/dandavison/delta)        | deltaview.nvim diff rendering                                   |
| Node.js                                             | prettierd / ts_ls and other JS-based mason tools                |
| [uv](https://github.com/astral-sh/uv)               | Python DAP (`dap-python` launches debugpy via `uv run`)         |
| Claude Code CLI                                     | Claude Code integration (`claude` on your PATH)                 |
| [Codex CLI](https://github.com/openai/codex)        | Codex integration (`codex` on your PATH)                        |
| Rust toolchain                                      | `rust-analyzer`, `rustfmt`, `cargo`, and related Rust tooling   |
| tmux                                                | vim-tmux-navigator pane switching                               |
| [yazi](https://github.com/sxyazi/yazi)              | File browser (`<leader>fy`)                                     |
| [nixd](https://github.com/nix-community/nixd)       | Nix LSP (enabled in lspconfig, not in mason — install manually) |
| [nixfmt](https://github.com/NixOS/nixfmt)           | Nix formatter used by nixd (manual install)                     |
| [codebook-lsp](https://github.com/blopker/codebook) | Spell-check LSP toggled by `<leader>cb` (manual install)        |
| [kdl-lsp](https://github.com/kdl-org/kdl-rs)        | KDL LSP (enabled in lspconfig, not in mason — install manually) |

### Auto-installed via Mason

Mason installs the configured language servers, formatters, and linters on first launch. Debug adapters install when nvim-dap first loads.

| Type       | Tools                                                                                                                                                  |
| ---------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| LSP        | `azure_pipelines_ls`, `bashls`, `cssls`, `gopls`, `html`, `jsonls`, `lua_ls`, `pyright`, `tailwindcss`, `taplo`, `ts_ls`, `yamlls`, `zls`              |
| Formatters | `gofumpt`, `goimports`, `kdlfmt`, `oxfmt`, `prettierd`, `ruff`, `shfmt`, `stylua`, `yamlfmt` (`rustfmt`, `zigfmt`, `fish_indent` via their toolchains) |
| Linters    | `oxlint`, `ruff`, `selene`, `shellcheck`, `statix`                                                                                                     |
| DAP        | `codelldb`, `delve`, `js-debug-adapter`                                                                                                                |

mason-lspconfig automatically enables supported servers installed through Mason. nvim-lint runs `selene` on Lua files and `statix` on Nix files.

## Structure

```
init.lua                  entry point — sets leader, bootstraps lazy, schedules mappings
lua/
  dvim/health.lua         environment checks for :checkhealth dvim
  core/
    lazy.lua              lazy.nvim bootstrap + disabled built-ins
    options.lua           vim options, filetype registrations, diagnostics config
    mappings.lua          global keymaps
  plugin/                 one file per plugin spec (auto-imported by lazy)
  config/                 extended configs (snacks sub-modules, blink.cmp menu drawing)
  util/
    icons.lua             icon constants
    mason-status.lua      mason status helpers
snippets/                 filetype snippet files (LuaSnip)
```

## Plugins

### UI

| Plugin                                                                               | Description                                                                                                                          |
| ------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------ |
| [catppuccin](https://github.com/catppuccin/nvim)                                     | Colorscheme                                                                                                                          |
| [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim)                         | Statusline                                                                                                                           |
| [noice.nvim](https://github.com/folke/noice.nvim)                                    | Styled cmdline, messages, and popupmenu                                                                                              |
| [snacks.nvim](https://github.com/folke/snacks.nvim)                                  | Dashboard, explorer, indent guides, scroll animation, statuscolumn, notifier, image preview                                          |
| [bufferline.nvim](https://github.com/akinsho/bufferline.nvim)                        | Buffer tabs                                                                                                                          |
| [which-key.nvim](https://github.com/folke/which-key.nvim)                            | Keybind popup hints                                                                                                                  |
| [mini.icons](https://github.com/nvim-mini/mini.icons)                                | Icon provider                                                                                                                        |
| [nvim-highlight-colors](https://github.com/davychhouk/nvim-highlight-colors)         | Inline color swatches (personal fork of [brenoprata10/nvim-highlight-colors](https://github.com/brenoprata10/nvim-highlight-colors)) |
| [vim-highlighturl](https://github.com/itchyny/vim-highlighturl)                      | Underline URLs                                                                                                                       |
| [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim) | Rendered markdown in buffer                                                                                                          |

### Navigation

| Plugin                                                | Description                                               |
| ----------------------------------------------------- | --------------------------------------------------------- |
| [snacks picker](https://github.com/folke/snacks.nvim) | Fuzzy finder for files, buffers, grep, LSP, git, and more |
| [flash.nvim](https://github.com/folke/flash.nvim)     | Jump and search navigation                                |
| [nvim-ufo](https://github.com/kevinhwang91/nvim-ufo)  | Folding with LSP/indent providers                         |

### Editing

| Plugin                                                        | Description                                      |
| ------------------------------------------------------------- | ------------------------------------------------ |
| [blink.cmp](https://github.com/saghen/blink.cmp)              | Completion engine                                |
| [LuaSnip](https://github.com/L3MON4D3/LuaSnip)                | Snippet engine with custom JS snippets           |
| [mini.surround](https://github.com/nvim-mini/mini.surround)   | Surround text objects                            |
| [mini.pairs](https://github.com/nvim-mini/mini.pairs)         | Auto-pair brackets and quotes                    |
| [mini.splitjoin](https://github.com/nvim-mini/mini.splitjoin) | Toggle args/arrays between single and multi line |
| [mini.ai](https://github.com/nvim-mini/mini.ai)               | Extended text objects                            |
| [mini.align](https://github.com/nvim-mini/mini.align)         | Align text interactively                         |
| [mini.move](https://github.com/nvim-mini/mini.move)           | Move lines and selections                        |
| [nvim-ts-autotag](https://github.com/windwp/nvim-ts-autotag)  | Auto-close and rename HTML tags                  |
| [grug-far.nvim](https://github.com/MagicDuck/grug-far.nvim)   | Search and replace UI                            |
| [conform.nvim](https://github.com/stevearc/conform.nvim)      | Formatter runner                                 |
| [coerce.nvim](https://github.com/gregorias/coerce.nvim)       | Case coercion (camel, snake, kebab, etc.)        |

### Git

| Plugin                                                            | Description                                  |
| ----------------------------------------------------------------- | -------------------------------------------- |
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim)       | Inline hunk signs, inline blame, stage hunks |
| [snacks lazygit](https://github.com/folke/snacks.nvim)            | Floating lazygit window                      |
| [deltaview.nvim](https://github.com/kokusenz/deltaview.nvim)      | Delta-powered diff viewer                    |
| [todo-comments.nvim](https://github.com/folke/todo-comments.nvim) | Highlight and search TODO/FIXME/etc comments |

### LSP & Tooling

| Plugin                                                      | Description                                            |
| ----------------------------------------------------------- | ------------------------------------------------------ |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig)  | LSP client configs                                     |
| [mason.nvim](https://github.com/mason-org/mason.nvim)       | LSP, linter, and formatter installer                   |
| [nvim-lint](https://github.com/mfussenegger/nvim-lint)      | Asynchronous linter runner                             |
| [lazydev.nvim](https://github.com/folke/lazydev.nvim)       | Lua LSP for Neovim config and plugin development       |
| [schemastore.nvim](https://github.com/b0o/schemastore.nvim) | SchemaStore catalog for jsonls                         |
| [trouble.nvim](https://github.com/folke/trouble.nvim)       | Diagnostics and LSP results list                       |
| [rustaceanvim](https://github.com/mrcjkb/rustaceanvim)      | Enhanced Rust LSP (rust-analyzer)                      |
| [nvim-dap](https://github.com/mfussenegger/nvim-dap)        | Debug adapter protocol client with UI and virtual text |

### Treesitter

| Plugin                                                                | Description                          |
| --------------------------------------------------------------------- | ------------------------------------ |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | Syntax highlighting and indentation  |

The [ghostty](https://github.com/bezhermoso/tree-sitter-ghostty) and [tmux](https://github.com/Freed-Wu/tree-sitter-tmux) grammars are registered as custom parsers during `TSUpdate`. The configuration also requests both parsers at startup.

### Testing

| Plugin                                                             | Description                                                |
| ------------------------------------------------------------------ | ---------------------------------------------------------- |
| [neotest](https://github.com/nvim-neotest/neotest)                 | Test runner with summary, output, and DAP-strategy support |
| [neotest-golang](https://github.com/fredrikaverpil/neotest-golang) | Go adapter (`go test`)                                     |
| [neotest-python](https://github.com/nvim-neotest/neotest-python)   | Python adapter (pytest / unittest)                         |
| [neotest-vitest](https://github.com/marilari88/neotest-vitest)     | JS/TS adapter (Vitest)                                     |

Rust tests use rustaceanvim’s built-in neotest adapter. Make sure the project has the relevant test runner available, such as `go test`, Python’s `unittest` or `pytest`, Vitest, or `cargo test`.

### AI

| Plugin                                                      | Description             |
| ----------------------------------------------------------- | ----------------------- |
| [claudecode.nvim](https://github.com/coder/claudecode.nvim) | Claude Code integration |
| [codex.nvim](https://github.com/nwiizo/codex.nvim)          | Codex CLI integration   |

### Productivity

| Plugin                                                                  | Description                                      |
| ----------------------------------------------------------------------- | ------------------------------------------------ |
| [auto-session](https://github.com/rmagatti/auto-session)                | Automatic session save and restore               |
| [vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator) | Seamless pane navigation between Neovim and tmux |
| [quicker.nvim](https://github.com/stevearc/quicker.nvim)                | Better quickfix UI                               |
| [neorg](https://github.com/nvim-neorg/neorg)                            | Note-taking and organization                     |
| [lorem.nvim](https://github.com/derektata/lorem.nvim)                   | Lorem ipsum generator                            |

## Snacks.nvim

[snacks.nvim](https://github.com/folke/snacks.nvim) is the backbone of this config. The following modules are enabled:

| Module         | Description                                                          |
| -------------- | -------------------------------------------------------------------- |
| `animate`      | Smooth animations for UI transitions                                 |
| `bigfile`      | Disables heavy features for large files                              |
| `dashboard`    | Startup screen (see below)                                           |
| `dim`          | Focus the active scope by dimming surrounding code                   |
| `explorer`     | File tree explorer                                                   |
| `git`          | Git utility helpers (`gitbrowse` opens current line/file in browser) |
| `image`        | Inline image preview                                                 |
| `indent`       | Indent scope guides                                                  |
| `input`        | Styled vim.ui.input replacement                                      |
| `lazygit`      | Floating lazygit window                                              |
| `notifier`     | Styled notification system                                           |
| `picker`       | Fuzzy finder (files, grep, LSP, git, and more)                       |
| `profiler`     | Startup and runtime profiler                                         |
| `quickfile`    | Fast file opening before plugins load                                |
| `scope`        | Scope-aware indent/navigation                                        |
| `scratch`      | Persistent filetype scratch buffers                                  |
| `scroll`       | Smooth scrolling                                                     |
| `statuscolumn` | Custom status column (signs, folds, line numbers)                    |
| `terminal`     | Floating/split terminal                                              |
| `toggle`       | Toggleable UI options (see below)                                    |
| `words`        | Auto-show LSP references and jump between them                       |
| `zen`          | Distraction-free zen and zoom modes                                  |

### Dashboard

Custom ASCII "DVIM" banner with a quick-action menu:

| Key | Action   |
| --- | -------- |
| `c` | Claude   |
| `x` | Codex    |
| `f` | Find     |
| `e` | Explorer |
| `l` | Lazy     |
| `m` | Mason    |
| `q` | Quit     |

Auto-reopens when the last real buffer is closed.

### Toggles

| Key          | Toggle                          |
| ------------ | ------------------------------- |
| `<leader>us` | Spelling                        |
| `<leader>uw` | Line wrap                       |
| `<leader>ul` | Line numbers                    |
| `<leader>uL` | Relative line numbers           |
| `<leader>ud` | Diagnostics                     |
| `<leader>uT` | Treesitter                      |
| `<leader>uh` | Inlay hints                     |
| `<leader>ug` | Indent guides                   |
| `<leader>uD` | Dim out-of-scope code           |
| `<leader>uz` | Zen mode                        |
| `<leader>uc` | Conceallevel                    |
| `<leader>ub` | Dark background                 |
| `<leader>uf` | Format on save (global)         |
| `<leader>uF` | Format on save (current buffer) |

## Keymaps

- Leader: `<Space>`
- Local leader: `\`

### General

| Key          | Action                             |
| ------------ | ---------------------------------- |
| `jk`         | Exit insert mode                   |
| `<ESC>`      | Clear search highlights            |
| `<S-u>`      | Redo                               |
| `gG`         | Select all                         |
| `<leader>/`  | Toggle comment                     |
| `<leader>rr` | Replace word under cursor (global) |
| `<leader>yc` | Yank, comment, paste current line  |
| `<leader>Q`  | Quit all                           |
| `<leader>R`  | Restart Neovim                     |
| `<leader>ch` | Checkhealth                        |

### Buffers (bufferline)

| Key                                           | Action                              |
| --------------------------------------------- | ----------------------------------- |
| `<Tab>` / `<S-Tab>`                           | Next / prev buffer                  |
| `<leader>bp`                                  | Pick buffer                         |
| `<leader>bn`                                  | New buffer                          |
| `<leader>bcc`                                 | Close buffer (pick)                 |
| `<leader>bca`                                 | Close all buffers                   |
| `<leader>bcl` / `<leader>bcr` / `<leader>bco` | Close buffers left / right / others |
| `<leader>bmn` / `<leader>bmp`                 | Move buffer next / prev             |
| `<leader>btc` / `<leader>btn` / `<leader>btp` | Close / next / prev tab             |

### Window Splits

| Key           | Action           |
| ------------- | ---------------- |
| `<leader>sph` | Split horizontal |
| `<leader>spv` | Split vertical   |
| `<leader>spe` | Equalize splits  |
| `<leader>spx` | Close split      |

### Motion (Flash)

| Key     | Action                          |
| ------- | ------------------------------- |
| `s`     | Flash jump (n/x/o)              |
| `S`     | Flash treesitter jump           |
| `r`     | Remote flash (operator-pending) |
| `R`     | Treesitter search (o/x)         |
| `<C-s>` | Toggle flash in cmdline search  |

### Folds (ufo)

| Key  | Action                                      |
| ---- | ------------------------------------------- |
| `zR` | Open all folds                              |
| `zM` | Close all folds                             |
| `zK` | Peek folded lines (falls back to LSP hover) |

### Editing (mini)

| Key           | Action                             |
| ------------- | ---------------------------------- |
| `gsa`         | Add surrounding                    |
| `gsd`         | Delete surrounding                 |
| `gsr`         | Replace surrounding                |
| `gsf` / `gsF` | Find surrounding (right / left)    |
| `gsh`         | Highlight surrounding              |
| `gS`          | Split or join arguments (n + x)    |
| `ga` / `gA`   | Align / align with preview (n + x) |

Use `Alt-h`, `Alt-j`, `Alt-k`, or `Alt-l` to move the current line or visual selection left, down, up, or right.

### Treesitter Selection (normal buffers with a parser)

| Key    | Action                                          |
| ------ | ----------------------------------------------- |
| `<CR>` | Init node selection / expand to parent (visual) |
| `<BS>` | Shrink to child node (visual)                   |

### Pane Navigation (tmux)

| Key                                   | Action                                                                |
| ------------------------------------- | --------------------------------------------------------------------- |
| `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | Navigate left / down / up / right across Neovim splits and tmux panes |

### Markdown

| Key          | Action                 |
| ------------ | ---------------------- |
| `<leader>mt` | Toggle render-markdown |

### Find / Grep

| Key               | Action                       |
| ----------------- | ---------------------------- |
| `<leader><space>` | Smart find files             |
| `<leader>ff`      | Find files                   |
| `<leader>fg`      | Git files                    |
| `<leader>fr`      | Recent files                 |
| `<leader>fb`      | Buffers                      |
| `<leader>,`       | Buffers                      |
| `<leader>fp`      | Projects                     |
| `<leader>ft`      | TODO comments                |
| `<leader>fc`      | Find config file             |
| `<leader>fy`      | Browse files with yazi       |
| `<leader>sg`      | Grep                         |
| `<leader>sw`      | Grep word / visual selection |
| `<leader>sb`      | Buffer lines                 |
| `<leader>sB`      | Grep open buffers            |
| `<leader>sd`      | Diagnostics                  |
| `<leader>sD`      | Buffer diagnostics           |
| `<leader>sss`     | LSP symbols                  |
| `<leader>ssS`     | LSP workspace symbols        |
| `<leader>ssp`     | Search for plugin spec       |
| `<leader>sR`      | Resume last picker           |
| `<leader>su`      | Undo history                 |
| `<leader>:`       | Command history              |
| `<leader>sc`      | Command history              |
| `<leader>sC`      | Commands                     |
| `<leader>s/`      | Search history               |
| `<leader>s"`      | Registers                    |
| `<leader>sk`      | Keymaps                      |
| `<leader>sm`      | Marks                        |
| `<leader>sj`      | Jumps                        |
| `<leader>sq`      | Quickfix list                |
| `<leader>sl`      | Location list                |
| `<leader>sh`      | Help pages                   |
| `<leader>sM`      | Man pages                    |
| `<leader>sa`      | Autocmds                     |
| `<leader>sH`      | Highlights                   |
| `<leader>si`      | Icons                        |
| `<leader>uC`      | Colorschemes                 |

### Git

| Key           | Action                                       |
| ------------- | -------------------------------------------- |
| `<leader>gg`  | Lazygit                                      |
| `<leader>gs`  | Git status                                   |
| `<leader>gb`  | Git branches                                 |
| `<leader>gl`  | Git log                                      |
| `<leader>gL`  | Git log line                                 |
| `<leader>gd`  | Git diff hunks                               |
| `<leader>gS`  | Git stash                                    |
| `<leader>gf`  | Git log for file                             |
| `<leader>gB`  | Git browse (open in browser)                 |
| `<leader>ghs` | Stage hunk                                   |
| `<leader>ghr` | Reset hunk                                   |
| `<leader>ghS` | Stage buffer                                 |
| `<leader>ghR` | Reset buffer                                 |
| `<leader>ghp` | Preview hunk                                 |
| `<leader>ghb` | Blame line                                   |
| `<leader>ghd` | Toggle diff this                             |
| `]c` / `[c`   | Next / prev hunk                             |
| `ih`          | Hunk text object (operator-pending + visual) |

### LSP

**LSP navigation and jump history**

| Key                    | Action                                           |
| ---------------------- | ------------------------------------------------ |
| `gd`                   | Go to definition                                 |
| `gD`                   | Go to declaration                                |
| `gR`                   | References                                       |
| `gI`                   | Go to implementation                             |
| `gy`                   | Go to type definition                            |
| `<C-o>`                | Jump back (older position in jumplist)           |
| `<C-i>`                | Jump forward (newer position in jumplist)        |
| `g;` / `g,`            | Jump older / newer in change list                |
| <code>``</code> / `''` | Jump to position before last jump (exact / line) |

**Actions:**

| Key          | Action                                  |
| ------------ | --------------------------------------- |
| `K`          | Hover documentation                     |
| `<leader>ca` | Code action (normal + visual)           |
| `<leader>cf` | Format buffer / range (normal + visual) |
| `<leader>rn` | Rename symbol                           |
| `<leader>di` | Show line diagnostics (float)           |
| `[d` / `]d`  | Prev / next diagnostic                  |
| `<leader>rs` | Restart LSP                             |
| `<leader>cb` | Toggle Codebook for the current buffer  |

`K` and `[d` / `]d` are Neovim built-ins. `<leader>ca`, `<leader>rn`, and `<leader>rs` are buffer-local, set on LSP attach; the rest are global.

### Diagnostics & Trouble

| Key          | Action                               |
| ------------ | ------------------------------------ |
| `<leader>tx` | Diagnostics (Trouble)                |
| `<leader>tX` | Buffer diagnostics (Trouble)         |
| `<leader>cs` | Symbols (Trouble)                    |
| `<leader>cl` | LSP definitions/references (Trouble) |
| `<leader>tL` | Location list (Trouble)              |
| `<leader>tQ` | Quickfix list (Trouble)              |

### Debug (DAP)

| Key           | Action                                          |
| ------------- | ----------------------------------------------- |
| `<leader>dc`  | Start / continue                                |
| `<leader>dsi` | Step into                                       |
| `<leader>dso` | Step over                                       |
| `<leader>dsu` | Step out                                        |
| `<leader>db`  | Toggle breakpoint                               |
| `<leader>dB`  | Set conditional breakpoint                      |
| `<leader>dut` | Toggle DAP UI                                   |
| `<leader>dl`  | Run last                                        |
| `<leader>dt`  | Terminate session                               |
| `<leader>de`  | Eval under cursor / selection (normal + visual) |

### Testing (neotest)

| Key          | Action                   |
| ------------ | ------------------------ |
| `<leader>tt` | Run nearest test         |
| `<leader>tf` | Run tests in file        |
| `<leader>td` | Debug nearest test       |
| `<leader>tS` | Stop running test        |
| `<leader>tw` | Watch file tests         |
| `<leader>ts` | Toggle test summary      |
| `<leader>to` | Show test output (float) |
| `<leader>tp` | Toggle test output panel |

### UI / Toggles

| Key                   | Action                       |
| --------------------- | ---------------------------- |
| `<leader>e` / `<C-e>` | File explorer                |
| `<leader>z`           | Zen mode                     |
| `<leader>Z`           | Zoom                         |
| `<leader>x`           | Delete buffer                |
| `<leader>X`           | Delete other buffers         |
| `<C-t>`               | Toggle terminal              |
| `<leader>.`           | Scratch buffer               |
| `<leader>S`           | Select scratch buffer        |
| `<leader>N`           | Neovim news                  |
| `<leader>l`           | Open Lazy                    |
| `<leader>ms`          | Open Mason                   |
| `<leader>un`          | Dismiss notifications        |
| `<leader>uN`          | Notification history         |
| `]]` / `[[`           | Jump between word references |
| `<leader>cR`          | Rename file                  |
| `<leader>wr`          | Restore session              |
| `<leader>ws`          | Save session                 |

### Quickfix / Loclist

| Key         | Action                                            |
| ----------- | ------------------------------------------------- |
| `<leader>q` | Toggle quickfix (quicker)                         |
| `<leader>L` | Toggle loclist (quicker)                          |
| `]q` / `[q` | Next / prev quickfix                              |
| `]l` / `[l` | Next / prev loclist                               |
| `>` / `<`   | Expand / collapse quickfix context (in qf window) |

### Search & Replace (grug-far)

| Key           | Action                                     |
| ------------- | ------------------------------------------ |
| `<leader>grs` | Search and replace                         |
| `<leader>grf` | Search and replace in current file         |
| `<leader>grv` | Search and replace within visual selection |
| `<leader>grw` | Search word under cursor                   |

### Diff (Deltaview)

| Key           | Action           |
| ------------- | ---------------- |
| `<leader>dvm` | Toggle DeltaMenu |
| `<leader>dvl` | Toggle DeltaView |
| `<leader>dva` | Toggle Delta     |

### Coerce

| Key                | Action                                                                                |
| ------------------ | ------------------------------------------------------------------------------------- |
| `<leader>cr<case>` | Change case in normal or visual mode (`c` for camel, `s` for snake, `k` for kebab)    |

### AI

**Claude Code**

| Key           | Action                            |
| ------------- | --------------------------------- |
| `<leader>ccc` | Toggle Claude                     |
| `<leader>ccC` | Continue Claude                   |
| `<leader>ccr` | Resume Claude                     |
| `<leader>ccf` | Focus Claude                      |
| `<leader>ccb` | Add current buffer                |
| `<leader>ccs` | Send selection to Claude (visual) |
| `<leader>cca` | Accept diff                       |
| `<leader>ccd` | Deny diff                         |
| `<leader>cci` | Ignore all diffs                  |
| `<leader>ccm` | Select model                      |
| `<leader>cct` | Send text to Claude (visual)      |

**Codex**

| Key           | Action                                                   |
| ------------- | -------------------------------------------------------- |
| `<leader>cxx` | Toggle Codex (normal or terminal)                        |
| `<leader>cxC` | Continue the latest session                              |
| `<leader>cxr` | Pick a session to resume                                 |
| `<leader>cxf` | Start or focus Codex, or hide it if already focused      |
| `<leader>cxp` | Enter a prompt                                           |
| `<leader>cxa` | Draft a question about the current file or selection     |
| `<leader>cxe` | Draft an edit request for the selection (visual)         |
| `<leader>cxb` | Add the current file or selection without submitting     |
| `<leader>cxs` | Send the selection immediately (visual)                  |
| `<leader>cxd` | View tracked Git changes                                 |
| `<leader>cxv` | Ask Codex to review uncommitted changes                  |

- In an Ask or Edit draft, press `<C-s>` to submit.
- Successful chats close automatically. Reviews and failed commands keep their output until you close it with `<C-q>`. During a running session, `<C-q>` hides the pane.
- Use `<leader>cxx`, `:Codex`, or `:CodexToggle` to read the latest hidden output. A running session takes priority. Starting a new review discards previous hidden output.
- Before continuing, resuming, or starting a review, stop any running session with `:CodexStop`. Hiding the pane keeps the session running.

### Neorg

The notes workspace is the `neorg` folder in your Dropbox directory, defaulting to `~/Dropbox/neorg`. The `<leader>n` shortcuts work globally. The remaining shortcuts apply in `.norg` files.

| Key                                    | Action                                                                   |
| -------------------------------------- | ------------------------------------------------------------------------ |
| `<leader>ni`                           | Open Neorg index                                                         |
| `<leader>nj`                           | Today's journal entry                                                    |
| `<leader>nt`                           | Journal table of contents                                                |
| `<leader>nn`                           | New note                                                                 |
| `<leader>nf`                           | Find notes (picker)                                                      |
| `<leader>ng`                           | Grep notes (picker)                                                      |
| `<CR>`                                 | Follow link (buffer-local)                                               |
| `gO`                                   | Table of contents                                                        |
| `<localleader>td/tu/tp/th/tc/tr/ti/ta` | Task done/undone/pending/on-hold/cancelled/recurring/important/ambiguous |
| `<localleader>lt` / `<localleader>li`  | Toggle / invert list type                                                |
| `<localleader>id`                      | Insert date                                                              |
| `<localleader>cm`                      | Magnify code block                                                       |

## Support

If you read this far, please consider starring the repo ⭐.

## License

[MIT](LICENSE)
