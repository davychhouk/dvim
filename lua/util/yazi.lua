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
      for _, path in ipairs(ok and picked or {}) do
        vim.cmd.edit(vim.fn.fnameescape(path))
      end
    end,
  })
  vim.cmd.startinsert()
end
