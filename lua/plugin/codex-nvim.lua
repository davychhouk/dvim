return {
  "nwiizo/codex.nvim",
  name = "nwiizo-codex.nvim",
  lazy = false,
  opts = {
    terminal = {
      split_width_percentage = 0.375,
    },
  },
  config = function(_, opts)
    require("codex").setup(opts)
    vim.api.nvim_create_user_command("CodexToggle", "Codex", {})
    vim.api.nvim_create_autocmd("User", {
      pattern = { "CodexStarted", "CodexOpened" },
      callback = function(event)
        vim.wo[event.data.winid].winfixwidth = true
      end,
    })
    vim.api.nvim_create_autocmd("User", {
      pattern = "CodexStarted",
      callback = function(event)
        local buf = event.data.bufnr
        vim.keymap.set({ "n", "t" }, "<C-q>", "<cmd>CodexClose<cr>", { buffer = buf, desc = "Hide Codex" })
        vim.api.nvim_create_autocmd("WinEnter", {
          buffer = buf,
          command = "startinsert",
        })
      end,
    })
  end,
  keys = {
    { "<leader>cx", "<cmd>Codex<cr>", mode = { "n", "t" }, desc = "Toggle Codex" },
  },
}
