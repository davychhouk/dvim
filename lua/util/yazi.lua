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
    on_exit = function()
      win:close()
      -- yazi only writes the chooser file when something was picked.
      local ok, picked = pcall(vim.fn.readfile, chooser)
      os.remove(chooser)
      -- Open picks in a file window or the dashboard, never over the quickfix list or a terminal.
      if ok and vim.bo.buftype ~= "" then
        local target = vim.iter(vim.api.nvim_tabpage_list_wins(0)):find(function(w)
          local bo = vim.bo[vim.api.nvim_win_get_buf(w)]
          return bo.buftype == "" or bo.filetype == "snacks_dashboard"
        end)
        if target then
          vim.api.nvim_set_current_win(target)
        else
          vim.cmd.split()
        end
      end
      for _, path in ipairs(ok and picked or {}) do
        -- :edit on the current file would reload it and drop unsaved changes.
        if vim.uv.fs_realpath(path) ~= vim.uv.fs_realpath(vim.api.nvim_buf_get_name(0)) then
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
