local plugins = vim.fn.stdpath("data") .. "/lazy/"
vim.opt.rtp:prepend(".")
vim.opt.rtp:append(plugins .. "schemastore.nvim")
vim.opt.rtp:append(plugins .. "nvim-treesitter")
vim.opt.rtp:append(plugins .. "snacks.nvim")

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
  vim.api.nvim_feedkeys(vim.keycode("iservices:<CR>web:<CR>ports:<CR>- a<CR>- b<Esc>"), "tx", false)
  local text = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
  assert(text == "services:\n  web:\n    ports:\n      - a\n      - b", name .. " indented as:\n" .. text)
end
vim.cmd.edit(vim.fn.tempname() .. ".lua")
assert(vim.bo.indentexpr:find("nvim-treesitter", 1, true), "Tree-sitter indentation lost outside YAML")

require("plugin.nvim-lspconfig").config()
local toggle = vim.fn.maparg("\\cb", "n", false, true).callback
-- A stub that never answers keeps the server in initialization, the hardest state to toggle in.
local bin = vim.fn.tempname()
vim.fn.mkdir(bin)
vim.fn.writefile({ "#!/bin/sh", "exec sleep 10" }, bin .. "/codebook-lsp")
vim.fn.setfperm(bin .. "/codebook-lsp", "rwxr-xr-x")
vim.env.PATH = bin .. ":" .. vim.env.PATH

local function codebook(buf)
  return vim.lsp.get_clients({ name = "codebook", bufnr = buf, _uninitialized = true })
end
local first = vim.api.nvim_get_current_buf()
toggle()
vim.cmd.edit(vim.fn.tempname() .. ".md")
local second = vim.api.nvim_get_current_buf()
toggle()
local client = assert(codebook(first)[1], "Codebook did not start")
assert(#codebook() == 1 and #codebook(second) == 1, "Buffers should share one Codebook server")

local function publish()
  client.handlers["textDocument/publishDiagnostics"](nil, {
    uri = vim.lsp.util.make_text_document_params(second).uri,
    diagnostics = {
      { message = "typo", range = { start = { line = 0, character = 0 }, ["end"] = { line = 0, character = 1 } } },
    },
  }, { client_id = client.id, method = "textDocument/publishDiagnostics" })
  return #vim.diagnostic.get(second)
end
assert(publish() == 1, "Codebook diagnostics were dropped")
toggle()
assert(#codebook(second) == 0, "Codebook still attached to current buffer")
assert(#codebook(first) == 1, "Codebook detached from the other buffer")
assert(#vim.diagnostic.get(second) == 0, "Diagnostics survived the toggle")
assert(publish() == 0, "Late diagnostics reached a detached buffer")
local buffers = #vim.api.nvim_list_bufs()
client.handlers["textDocument/publishDiagnostics"](
  nil,
  { uri = "file:///deleted.md", diagnostics = {} },
  { client_id = client.id, method = "textDocument/publishDiagnostics" }
)
assert(#vim.api.nvim_list_bufs() == buffers, "Late diagnostics recreated a deleted buffer")
vim.api.nvim_set_current_buf(first)
toggle()
assert(
  vim.wait(2000, function()
    return not vim.lsp.get_client_by_id(client.id)
  end),
  "Codebook should stop after the last detach"
)

require("snacks")
local picked = { bin .. "/a b.txt", bin .. "/$HOME.tsx" }
for _, path in ipairs(picked) do
  vim.fn.writefile({ "saved" }, path)
end
vim.fn.writefile(
  { "#!/bin/sh", '[ -z "$PICKED" ] || printf "%s\\n" "$PICKED" > "$2"', "exit ${YAZI_EXIT:-0}" },
  bin .. "/yazi"
)
vim.fn.setfperm(bin .. "/yazi", "rwxr-xr-x")
local function yazi(paths)
  vim.env.PICKED = table.concat(paths, "\n")
  local wins = #vim.api.nvim_list_wins()
  require("util.yazi")()
  assert(#vim.api.nvim_list_wins() > wins, "Yazi did not open a float")
  local float = vim.api.nvim_get_current_win()
  for _, key in ipairs({ "<C-h>", "<C-j>", "<C-k>", "<C-l>" }) do
    assert(vim.fn.maparg(key, "t", false, true).buffer == 1, key .. " would leave the yazi float")
  end
  assert(
    vim.wait(2000, function()
      return not vim.api.nvim_win_is_valid(float)
    end),
    "Yazi float stayed open"
  )
  -- Headless nvim never applies yazi's startinsert, and a pending one hides later errors.
  vim.cmd.stopinsert()
end
yazi(picked)
local opened = vim.tbl_map(function(buf)
  return vim.fs.basename(buf.name)
end, vim.fn.getbufinfo({ buflisted = 1 }))
for _, path in ipairs(picked) do
  assert(vim.list_contains(opened, vim.fs.basename(path)), "Yazi pick was not opened: " .. path)
end
local current = vim.api.nvim_get_current_buf()
yazi({})
assert(vim.api.nvim_get_current_buf() == current, "Quitting yazi changed the buffer")
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "unsaved" })
yazi({ picked[2] })
assert(vim.bo.modified and vim.fn.getline(1) == "unsaved", "Picking the current file dropped unsaved changes")
local link, prefix = bin .. "/link.tsx", bin .. "/$HOME.ts"
assert(vim.uv.fs_link(picked[2], link))
vim.fn.writefile({ "saved" }, prefix)
yazi({ link, prefix })
assert(vim.bo[current].modified, "Picking a hard link to the current file dropped unsaved changes")
assert(vim.fn.expand("%:t") == vim.fs.basename(prefix), "Yazi pick was mistaken for the current file")
vim.cmd.copen()
yazi({ picked[1] })
assert(vim.fn.getqflist({ winid = 0 }).winid ~= 0, "Yazi pick replaced the quickfix list")
assert(vim.fn.expand("%:t") == vim.fs.basename(picked[1]), "Yazi pick did not open from quickfix")
for i, open in ipairs({ "copen", "terminal sleep 10", "enew | setlocal winfixbuf" }) do
  vim.cmd(open)
  vim.cmd.only()
  -- Codex sets its pane up like this.
  vim.wo.number, vim.wo.relativenumber, vim.wo.signcolumn = false, false, "no"
  local buf = vim.api.nvim_get_current_buf()
  -- A buffer that was shown before would bring its own window options.
  yazi({ bin .. "/new" .. i })
  assert(#vim.fn.win_findbuf(buf) == 1, "Yazi pick replaced the only window: " .. open)
  assert(vim.fn.expand("%:t") == "new" .. i, "Yazi pick did not open beside: " .. open)
  assert(
    vim.wo.number and vim.wo.relativenumber and vim.wo.signcolumn == "yes",
    "Yazi split kept pane options: " .. open
  )
  vim.api.nvim_buf_delete(buf, { force = true })
end
vim.wo.winfixbuf = true
yazi({ bin .. "/new3" })
assert(#vim.api.nvim_list_wins() == 1, "Picking the current file in a fixed window opened a split")
vim.cmd.copen()
yazi({ picked[1] })
assert(#vim.api.nvim_list_wins() == 3, "Yazi pick did not split beside a fixed window")
vim.cmd.only()

vim.cmd("vsplit | wincmd l")
local last = vim.api.nvim_get_current_win()
vim.cmd("botright split | terminal sleep 10")
vim.cmd("botright copen")
yazi({ picked[2] })
assert(vim.api.nvim_get_current_win() == last, "Yazi pick skipped the last used file window")
vim.cmd.only()

Snacks.terminal.open("sleep 10", { auto_close = false, win = { position = "float" } })
local term, job = vim.api.nvim_get_current_win(), vim.bo.channel
yazi({ picked[1] })
assert(term ~= last and not vim.api.nvim_win_is_valid(term), "A floating terminal covers the yazi pick")
assert(vim.api.nvim_get_current_win() == last, "Yazi pick did not leave the floating terminal")
assert(vim.fn.jobwait({ job }, 0)[1] == -1, "Yazi pick stopped the floating terminal")

Snacks.scratch({ ft = "lua", root = bin })
local note = vim.api.nvim_get_current_win()
yazi({ picked[2] })
assert(note ~= last and not vim.api.nvim_win_is_valid(note), "The scratch note covers the yazi pick")
assert(vim.api.nvim_get_current_win() == last, "Yazi pick did not focus the last used file window")
assert(vim.fn.expand("%:t") == vim.fs.basename(picked[2]), "Yazi pick did not open from the scratch note")
Snacks.zen()
local zen = vim.api.nvim_get_current_win()
yazi({ picked[1] })
assert(zen ~= last and vim.api.nvim_get_current_win() == zen, "Yazi pick left zen mode")
assert(vim.fn.expand("%:t") == vim.fs.basename(picked[1]), "Yazi pick did not open in zen mode")
Snacks.zen()

local notify, messages = vim.notify, {}
vim.notify = function(msg)
  table.insert(messages, msg)
end
yazi({})
vim.env.YAZI_EXIT = "3"
yazi({})
vim.notify = notify
assert(#messages == 1 and messages[1]:find("code 3", 1, true), "Only a failing yazi should report an error")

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
toggle()
assert(#codebook() == 0, "Codebook started without its executable")

local function health()
  vim.cmd("checkhealth dvim")
  local report
  assert(
    vim.wait(2000, function()
      report = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
      return report:find("tmux missing", 1, true) ~= nil
    end),
    "Health report did not finish"
  )
  local split = assert(report:find("Optional integrations", 1, true))
  return report:sub(1, split), report:sub(split)
end
local required, optional = health()
for _, tool in ipairs({ "c++", "cc", "curl", "fd", "git", "rg", "tar", "tree-sitter" }) do
  assert(required:find("ERROR Install " .. tool .. " for", 1, true), "Missing " .. tool .. " went undetected")
end
assert(not optional:find("ERROR", 1, true), "Missing optional tools should not be errors")

vim.fn.rename(bin .. "/codebook-lsp", bin .. "/fdfind")
vim.env.PATH = bin
required = health()
assert(not required:find("for file finder", 1, true), "fdfind should satisfy the file finder")
