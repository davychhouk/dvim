# Changelog

All notable changes to this project are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project uses [Semantic Versioning](https://semver.org/).

## [1.0.5] - 2027-01-02

### Added

- `<leader>fy` opens yazi in a float to browse and pick files ([#49](https://github.com/davychhouk/dvim/pull/49)).

### Fixed

- The Codex pane no longer shows the terminal input hint ([#51](https://github.com/davychhouk/dvim/pull/51)).

## [1.0.4] - 2026-12-26

### Added

- `:checkhealth dvim` reports required tools separately from optional integrations ([#46](https://github.com/davychhouk/dvim/pull/46)).

### Changed

- `<leader>cb` toggles Codebook for the current buffer only ([#46](https://github.com/davychhouk/dvim/pull/46)).

### Fixed

- Headless startup exits with an error when lazy.nvim cannot be cloned ([#46](https://github.com/davychhouk/dvim/pull/46)).
- Helm, Compose, GitLab and Azure Pipelines files keep native YAML indentation ([#46](https://github.com/davychhouk/dvim/pull/46)).

## [1.0.3] - 2026-12-21

### Added

- MIT license ([#44](https://github.com/davychhouk/dvim/pull/44)).

### Changed

- `lazy-lock.json` is no longer tracked ([#44](https://github.com/davychhouk/dvim/pull/44)).

## [1.0.2] - 2026-12-20

### Changed

- Switched to [nwiizo/codex.nvim](https://github.com/nwiizo/codex.nvim). The Codex toggle moved from `<leader>cx` to `<leader>cxx` ([#43](https://github.com/davychhouk/dvim/pull/43)).

### Added

- Codex keymaps for resuming sessions, sending selections and reviewing uncommitted changes. Reopen the panel to read hidden review output or errors ([#43](https://github.com/davychhouk/dvim/pull/43)).

## [1.0.1] - 2026-12-20

### Fixed

- In a terminal, `<C-h/j/k/l>` stays in terminal mode when there is no window to move to ([#41](https://github.com/davychhouk/dvim/pull/41)).

### Changed

- Plugins updated ([#41](https://github.com/davychhouk/dvim/pull/41)).

## [1.0.0] - 2026-12-18

First tagged release.

### Added

- Claude Code integration with diff and model keymaps ([#13](https://github.com/davychhouk/dvim/pull/13)).
- Codex integration in a side panel ([#16](https://github.com/davychhouk/dvim/pull/16)).
- Dashboard layout with Claude Code and Codex entries ([#2](https://github.com/davychhouk/dvim/pull/2), [#30](https://github.com/davychhouk/dvim/pull/30)).
- Formatting with conform.nvim, plus a manual format keymap ([#3](https://github.com/davychhouk/dvim/pull/3), [#8](https://github.com/davychhouk/dvim/pull/8)).
- LSP code lens and inlay hints ([#8](https://github.com/davychhouk/dvim/pull/8)).
- Linting with nvim-lint: statix, selene and oxlint ([#7](https://github.com/davychhouk/dvim/pull/7)).
- Testing with neotest: Go, Python, Vitest and Rust adapters ([#10](https://github.com/davychhouk/dvim/pull/10)).
- Zig and KDL language support ([#14](https://github.com/davychhouk/dvim/pull/14), [#21](https://github.com/davychhouk/dvim/pull/21)).
- Neorg journal template, TOC keymap, conceal and LSP completion ([#20](https://github.com/davychhouk/dvim/pull/20)).
- Python triple-quote docstring pairs in mini.pairs ([#15](https://github.com/davychhouk/dvim/pull/15)).
- CI that runs StyLua, Selene, a headless startup check and a Codex exit test ([#32](https://github.com/davychhouk/dvim/pull/32), [#38](https://github.com/davychhouk/dvim/pull/38)).

### Changed

- Better Blink completion sources ([#18](https://github.com/davychhouk/dvim/pull/18)).
- Window borders, notifications and the Snacks input popup restyled ([#1](https://github.com/davychhouk/dvim/pull/1), [#4](https://github.com/davychhouk/dvim/pull/4), [#5](https://github.com/davychhouk/dvim/pull/5)).
- Lua formatted with StyLua, using 2-space indentation ([#12](https://github.com/davychhouk/dvim/pull/12)).
- Config cleanup from reviews ([#27](https://github.com/davychhouk/dvim/pull/27)).

### Fixed

- Exiting Codex cleanly now closes its panel instead of leaving an empty split ([#38](https://github.com/davychhouk/dvim/pull/38)).
- Rendered Markdown soft-wraps, and image icons are no longer shown ([#34](https://github.com/davychhouk/dvim/pull/34), [#36](https://github.com/davychhouk/dvim/pull/36)).
- rust-analyzer no longer gets stuck scanning the root at 100% ([#17](https://github.com/davychhouk/dvim/pull/17)).
- Highlight, Treesitter indentation and startup problems after plugin updates ([#19](https://github.com/davychhouk/dvim/pull/19), [#22](https://github.com/davychhouk/dvim/pull/22), [#25](https://github.com/davychhouk/dvim/pull/25)).
- Filetype patterns, Azure LSP gating and DAP handlers ([#23](https://github.com/davychhouk/dvim/pull/23)).
- Dashboard, quote handling, test debugging and plugin loading ([#24](https://github.com/davychhouk/dvim/pull/24)).
- claudecode.nvim no longer crashes on Markdown diffs ([#6](https://github.com/davychhouk/dvim/pull/6)).
- neotest setup type annotation ([#11](https://github.com/davychhouk/dvim/pull/11)).

[1.0.5]: https://github.com/davychhouk/dvim/compare/v1.0.4...v1.0.5
[1.0.4]: https://github.com/davychhouk/dvim/compare/v1.0.3...v1.0.4
[1.0.3]: https://github.com/davychhouk/dvim/compare/v1.0.2...v1.0.3
[1.0.2]: https://github.com/davychhouk/dvim/compare/v1.0.1...v1.0.2
[1.0.1]: https://github.com/davychhouk/dvim/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/davychhouk/dvim/releases/tag/v1.0.0
