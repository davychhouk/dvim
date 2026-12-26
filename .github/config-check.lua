local plugins = vim.fn.stdpath("data") .. "/lazy/"
vim.opt.rtp:prepend(".")
vim.opt.rtp:append(plugins .. "schemastore.nvim")
vim.opt.rtp:append(plugins .. "nvim-treesitter")

vim.cmd("filetype indent on")
require("core.options")
require("nvim-treesitter").install = function() end
require("plugin.nvim-treesitter").config()
assert(vim.treesitter.language.add("yaml"), "Missing YAML parser")
assert(vim.treesitter.query.get("yaml", "indents"), "Missing YAML indent query")
for name, ft in pairs({
  ["plain.yaml"] = "yaml",
  ["values.yaml"] = "yaml.helm-values",
  ["docker-compose.yml"] = "yaml.docker-compose",
  [".gitlab-ci.yml"] = "yaml.gitlab",
  ["azure-pipelines.yml"] = "yaml.azure-pipelines",
}) do
  vim.cmd.edit(vim.fn.tempname() .. "/" .. name)
  assert(vim.bo.filetype == ft, name .. ": " .. vim.bo.filetype)
  assert(vim.bo.indentexpr:find("GetYAMLIndent"), name .. ": " .. vim.bo.indentexpr)
end

require("plugin.nvim-lspconfig").config()
local toggle = vim.fn.maparg("\\cb", "n", false, true).callback
-- Keep the server in initialization while toggling two real buffer attachments.
local first = vim.api.nvim_get_current_buf()
local id = assert(vim.lsp.start({ name = "codebook", cmd = { "sleep", "10" } }), "Codebook test client failed")
vim.cmd.new()
assert(vim.lsp.buf_attach_client(0, id), "Could not share Codebook")
toggle()
assert(not vim.lsp.buf_is_attached(0, id), "Codebook still attached to current buffer")
assert(vim.lsp.buf_is_attached(first, id), "Codebook detached from the other buffer")
vim.api.nvim_set_current_buf(first)
toggle()
assert(
  vim.wait(2000, function()
    return not vim.lsp.get_client_by_id(id)
  end),
  "Codebook should stop after the last detach"
)

local bootstrap = vim
  .system({ vim.v.progpath, "--headless", "-i", "NONE", "-u", "lua/core/lazy.lua", "+qa" }, {
    env = { PATH = "", XDG_DATA_HOME = vim.fn.tempname() },
    timeout = 5000,
  })
  :wait()
assert(
  bootstrap.code == 1 and (bootstrap.stdout .. bootstrap.stderr):find("Failed to clone lazy.nvim", 1, true),
  "Expected bootstrap failure without Git"
)

vim.env.PATH = ""
vim.cmd("checkhealth dvim")
assert(
  vim.wait(2000, function()
    return vim.fn.search("Install rg for grep picker", "nw") > 0
  end),
  "Missing ripgrep went undetected"
)
