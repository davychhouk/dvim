local path = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(path) then
  local repo = "https://github.com/folke/lazy.nvim.git"
  local ok, out = pcall(vim.fn.system, { "git", "clone", "--filter=blob:none", "--branch=stable", repo, path })
  if not ok or vim.v.shell_error ~= 0 then
    if #vim.api.nvim_list_uis() == 0 then
      print("Failed to clone lazy.nvim:\n" .. out)
      os.exit(1)
    end
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end

vim.opt.rtp:prepend(path)

local opts = {
  checker = {
    enabled = true,
    notify = false,
  },
  change_detection = {
    notify = false,
  },
  rocks = {
    enabled = false,
  },
  performance = {
    rtp = {
      reset = true,
      disabled_plugins = {
        "gzip",
        "netrwPlugin",
        "rplugin",
        "spellfile",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
}

require("lazy").setup({ import = "plugin" }, opts)
