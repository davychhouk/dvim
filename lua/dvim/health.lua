local M = {}

function M.check()
  local health = vim.health
  health.start("dvim requirements")
  if vim.fn.has("nvim-0.12") == 1 then
    health.ok("Neovim 0.12 or newer")
  else
    health.error("Upgrade to Neovim 0.12 or newer")
  end

  for tool, purpose in
    vim.spairs({
      -- The neorg build calls cc and c++ by name.
      cc = "parser builds",
      ["c++"] = "parser builds",
      curl = "parser and Mason downloads",
      -- Debian and Ubuntu ship fd as fdfind; the picker accepts both.
      [vim.fn.executable("fdfind") == 1 and "fdfind" or "fd"] = "file finder",
      git = "plugin installation",
      gzip = "Mason downloads",
      lazygit = "Git UI",
      make = "native plugin builds",
      rg = "grep picker",
      tar = "parser and Mason downloads",
      ["tree-sitter"] = "parser compilation",
      unzip = "Mason downloads",
    })
  do
    local path = vim.fn.exepath(tool)
    if path == "" then
      health.error(("Install %s for %s"):format(tool, purpose))
    else
      health.ok(path)
    end
  end

  health.start("Optional integrations")
  for tool, purpose in
    vim.spairs({
      cargo = "Rust builds",
      rustfmt = "Rust formatting",
      claude = "Claude Code",
      ["codebook-lsp"] = "spell checking",
      codex = "Codex",
      delta = "diff rendering",
      ["kdl-lsp"] = "KDL language server",
      nixd = "Nix language server",
      nixfmt = "Nix formatting",
      node = "JavaScript tooling",
      ["rust-analyzer"] = "Rust language server",
      tmux = "pane navigation",
      uv = "Python debugging",
      yazi = "file browser",
    })
  do
    local path = vim.fn.exepath(tool)
    health.info(("%s — %s"):format(purpose, path ~= "" and path or tool .. " missing"))
  end
end

return M
