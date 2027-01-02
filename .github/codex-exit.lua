local api = vim.api
local plugins = vim.fn.stdpath("data") .. "/lazy/"
vim.opt.rtp:append(plugins .. "nwiizo-codex.nvim")
vim.opt.rtp:append(plugins .. "snacks.nvim")

vim.cmd.runtime("plugin/codex.lua")
local spec = dofile("lua/plugin/codex-nvim.lua")
spec.opts.cmd = { "sh", "-c", [[read -r reply && test "$reply" = /exit || { echo failed >&2; exit 1; }]] }
spec.config(nil, spec.opts)

local function open()
  vim.cmd.Codex()
  assert(vim.b.codex_nvim_terminal and vim.bo.buftype == "terminal", "expected a Codex terminal")
  assert(vim.wo.winfixwidth, "expected a fixed-width Codex pane")
  vim.wait(10)
  assert(vim.wo.winbar == "", "expected no Codex input hint")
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
local terminal = api.nvim_get_current_buf()
local pane = api.nvim_get_current_win()
vim.wo.winbar = "Review actions"
api.nvim_set_current_win(win)
api.nvim_set_current_win(pane)
vim.wait(10)
assert(vim.wo.winbar == "Review actions", "Codex replaced custom winbar actions")
-- Like which-key, process the scheduled refresh inside a non-nested autocmd.
api.nvim_create_autocmd("ModeChanged", {
  buffer = terminal,
  once = true,
  callback = function()
    vim.wait(10)
  end,
})
api.nvim_exec_autocmds("ModeChanged", { buffer = terminal })
vim.wait(10)
assert(vim.wo.winbar == "Review actions", "Codex hint survived a blocking ModeChanged handler")
vim.wo.winbar = ""
assert(vim.fn.maparg("<C-q>", "t") ~= "", "missing Codex hide mapping")
vim.cmd.CodexToggle()
assert(api.nvim_get_current_buf() == dashboard, "expected toggle to hide Codex")
open()
assert(api.nvim_get_current_buf() == terminal, "expected the same Codex session")
exit()
assert(api.nvim_get_current_win() == win and api.nvim_get_current_buf() == dashboard, "expected the original dashboard")
assert(vim.fn.winnr("$") == 1, "Codex left an empty split")

local function finish(channel, input)
  vim.fn.chansend(channel, input .. "\n")
  assert(
    vim.wait(2000, function()
      return require("codex").status().bufnr == nil
    end),
    "Codex did not finish"
  )
end

open()
local failed = api.nvim_get_current_buf()
finish(vim.bo.channel, "fail")
assert(api.nvim_get_current_buf() == failed and vim.fn.search("failed", "w") > 0, "Codex error disappeared")
api.nvim_feedkeys(vim.keycode("<C-q>"), "mx", false)
assert(not api.nvim_buf_is_valid(failed), "failed terminal stayed open")

local function hidden_review()
  vim.cmd.CodexReview()
  local output = api.nvim_get_current_buf()
  local channel = vim.bo.channel
  vim.cmd.CodexClose()
  finish(channel, "/exit")
  assert(api.nvim_get_current_buf() == dashboard, "hidden review stole focus")
  return output
end

local previous = hidden_review()
local output = hidden_review()
assert(not api.nvim_buf_is_valid(previous), "stale hidden review was not removed")
vim.cmd.CodexFocus()
assert(api.nvim_buf_is_valid(output), "starting a chat discarded the hidden review")
exit()
vim.cmd.CodexToggle()
assert(api.nvim_get_current_buf() == output and vim.wo.winfixwidth, "hidden review was not restored")
local review = api.nvim_get_current_win()
open()
local chat = api.nvim_get_current_win()
api.nvim_set_current_win(review)
api.nvim_feedkeys(vim.keycode("<C-q>"), "mx", false)
assert(not api.nvim_win_is_valid(review), "completed review stayed open")
assert(not api.nvim_buf_is_valid(output), "completed review buffer was not removed")
assert(api.nvim_win_is_valid(chat), "closing the review hid the active Codex session")
api.nvim_set_current_win(chat)
exit()

open()
api.nvim_win_close(win, false)
exit()
open()
exit()
