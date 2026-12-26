local plugins = vim.fn.stdpath("data") .. "/lazy/"
vim.opt.rtp:prepend(".")
vim.opt.rtp:append(plugins .. "schemastore.nvim")
vim.opt.rtp:append(plugins .. "nvim-treesitter")

vim.cmd("filetype indent on")
require("core.options")
require("nvim-treesitter").install = function() end
require("plugin.nvim-treesitter").config()
for _, name in ipairs({ "plain.yaml", "values.yaml", "docker-compose.yml", ".gitlab-ci.yml", "azure-pipelines.yml" }) do
  vim.cmd.edit(vim.fn.tempname() .. "/" .. name)
  assert(vim.treesitter.language.get_lang(vim.bo.filetype) == "yaml", name)
  assert(vim.bo.indentexpr:find("GetYAMLIndent"), name .. ": " .. vim.bo.indentexpr)
end

require("plugin.nvim-lspconfig").config()
local toggle = vim.fn.maparg("\\cb", "n", false, true).callback
local stopped = false
local client = {
  id = 1,
  attached_buffers = { true, true },
  stop = function()
    stopped = true
  end,
}
local get_clients, detach = vim.lsp.get_clients, vim.lsp.buf_detach_client
vim.lsp.get_clients = function(opts)
  assert(opts.name == "codebook" and opts.bufnr == 0, "Expected buffer-local Codebook lookup")
  return { client }
end
vim.lsp.buf_detach_client = function(buf, id)
  assert(buf == 0 and id == client.id, "Unexpected buffer or client")
  table.remove(client.attached_buffers)
end
toggle()
assert(not stopped, "Codebook still has another buffer")
toggle()
assert(stopped, "Codebook should stop after the last detach")
vim.lsp.get_clients, vim.lsp.buf_detach_client = get_clients, detach

vim.env.PATH = ""
vim.cmd("checkhealth dvim")
assert(
  vim.wait(2000, function()
    return vim.fn.search("Install rg for grep picker", "nw") > 0
  end),
  "Missing ripgrep went undetected"
)
