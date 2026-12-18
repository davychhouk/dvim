local api = vim.api
local plugins = vim.fn.stdpath("data") .. "/lazy/"
vim.opt.rtp:append(plugins .. "codex.nvim")
vim.opt.rtp:append(plugins .. "snacks.nvim")

local spec = dofile("lua/plugin/codex-nvim.lua")
spec.opts.cmd = { "sh", "-c", [[read -r reply && test "$reply" = /exit]] }
spec.config(nil, spec.opts)

local function open()
  vim.cmd.Codex()
  assert(vim.bo.filetype == "codex" and vim.bo.buftype == "terminal", "expected a Codex terminal")
end

local function exit()
  local buf = api.nvim_get_current_buf()
  vim.fn.chansend(vim.bo.channel, "/exit\n")
  assert(
    vim.wait(2000, function()
      return not api.nvim_buf_is_valid(buf)
    end),
    "Codex terminal was not removed"
  )
end

-- Match a real startup: the dashboard replaces the only listed buffer.
vim.bo.buflisted = false
local win = api.nvim_get_current_win()
require("snacks").dashboard.open({ win = win, sections = { { text = "DVIM" } } })
local dashboard = api.nvim_get_current_buf()
open()
exit()
assert(api.nvim_get_current_win() == win and api.nvim_get_current_buf() == dashboard, "expected the original dashboard")
assert(vim.fn.winnr("$") == 1, "Codex left an empty split")

open()
api.nvim_win_close(win, false)
exit()
open()
exit()
