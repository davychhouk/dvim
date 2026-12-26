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
      git = "plugin installation",
      rg = "grep picker",
      fd = "file finder",
      lazygit = "Git UI",
      ["tree-sitter"] = "parser compilation",
      make = "native plugin builds",
    })
  do
    local path = vim.fn.exepath(tool)
    if path == "" then
      health.error(("Install %s for %s"):format(tool, purpose))
    else
      health.ok(path)
    end
  end

  local has_compiler = false
  for _, cmd in ipairs({ "cc", "gcc", "clang", "cl", "zig" }) do
    if vim.fn.executable(cmd) == 1 then
      has_compiler = true
      break
    end
  end
  if not has_compiler then
    health.error("Install a C compiler for native plugin and parser builds")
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
      tmux = "pane navigation",
      uv = "Python debugging",
    })
  do
    local path = vim.fn.exepath(tool)
    health.info(("%s — %s"):format(purpose, path ~= "" and path or tool .. " missing"))
  end
end

return M
