-- Zen mode is also a float, but its file can be replaced.
local function is_float(win_id)
  local zen = package.loaded["snacks.zen"]
  return vim.api.nvim_win_get_config(win_id).relative ~= "" and not (zen and zen.win and zen.win.win == win_id)
end

-- Keep the quickfix list, terminals and fixed windows; only replace files and the dashboard.
local function usable(win_id)
  if not vim.api.nvim_win_is_valid(win_id) or is_float(win_id) or vim.wo[win_id].winfixbuf then
    return false
  end
  local bo = vim.bo[vim.api.nvim_win_get_buf(win_id)]
  return bo.buftype == "" or bo.filetype == "snacks_dashboard"
end

vim.api.nvim_create_autocmd("WinLeave", {
  callback = function()
    local win_id = vim.api.nvim_get_current_win()
    if usable(win_id) then
      vim.t.yazi_last_window = win_id
    end
  end,
})

return function()
  if vim.fn.executable("yazi") == 0 then
    vim.notify("yazi not found on PATH", vim.log.levels.ERROR)
    return
  end
  local file = vim.api.nvim_buf_get_name(0)
  local chooser = vim.fn.tempname()
  local version = vim.system({ "yazi", "--version" }):wait().stdout:match("%d+%.%d+%.%d+")
  local win = Snacks.win({
    style = "float",
    width = 0.9,
    height = 0.9,
    border = "rounded",
    title = version and " Yazi v" .. version .. " " or " Yazi ",
    title_pos = "center",
  })
  vim.fn.jobstart({ "yazi", "--chooser-file", chooser, vim.uv.fs_stat(file) and file or vim.fn.getcwd() }, {
    term = true,
    on_exit = function(_, code)
      -- Closing the float by hand also kills yazi; only report its own failures.
      if code ~= 0 and win:valid() then
        local output = vim.trim(table.concat(vim.api.nvim_buf_get_lines(win.buf, 0, -1, false), "\n"))
        vim.notify(("yazi exited with code %d\n%s"):format(code, output), vim.log.levels.ERROR)
      end
      win:close()
      -- yazi only writes the chooser file when something was picked.
      local ok, picked = pcall(vim.fn.readfile, chooser)
      os.remove(chooser)
      -- bufnr(path) matches by pattern, so a.ts would count as an open a.tsx.
      local function is_current(path)
        return vim.fn.bufexists(path) == 1 and vim.fn.bufadd(path) == vim.api.nvim_get_current_buf()
      end
      for _, path in ipairs(ok and picked or {}) do
        if not is_current(path) and not usable(vim.api.nvim_get_current_win()) then
          -- Hide a scratch note or floating terminal that would cover the pick; both live on in their buffer.
          if is_float(vim.api.nvim_get_current_win()) and vim.list_contains({ "", "terminal" }, vim.bo.buftype) then
            vim.api.nvim_win_close(0, false)
          end
          local last = vim.t.yazi_last_window or -1
          local target = usable(last) and last or vim.iter(vim.api.nvim_tabpage_list_wins(0)):find(usable)
          if target then
            vim.api.nvim_set_current_win(target)
          else
            vim.cmd.split()
            -- Codex clears these for every buffer in its window; match core/options.lua.
            vim.wo.number, vim.wo.relativenumber, vim.wo.signcolumn = true, true, "yes"
          end
        end
        -- :edit on the current file would reload it and drop unsaved changes.
        if not is_current(path) then
          vim.cmd.edit(vim.fn.fnameescape(path))
        end
      end
    end,
  })
  -- The global tmux navigation maps would move focus behind the float.
  for _, key in ipairs({ "<C-h>", "<C-j>", "<C-k>", "<C-l>" }) do
    vim.keymap.set("t", key, key, { buffer = win.buf })
  end
  vim.cmd.startinsert()
end
