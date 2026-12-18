return {
  "johnseth97/codex.nvim",
  cmd = { "Codex", "CodexToggle" },
  opts = {
    keymaps = {
      toggle = nil,
      quit = "<C-q>",
    },
    border = "rounded",
    width = 0.375,
    cmd = "codex",
    autoinstall = false,
    panel = true,
    use_buffer = false,
  },
  config = function(_, opts)
    require("codex").setup(opts)
    local state = require("codex.state")
    local group = vim.api.nvim_create_augroup("dvim_codex", { clear = true })
    vim.api.nvim_create_autocmd("TermClose", {
      group = group,
      callback = function(args)
        if vim.v.event.status ~= 0 or args.buf ~= state.buf then
          return
        end
        -- Neovim keeps the last window alive after its buffer is deleted.
        state.win = nil
        vim.schedule(function()
          -- Close windows first: deleting the current buffer with no other listed buffer swaps in an empty one instead.
          for _, win in ipairs(vim.fn.win_findbuf(args.buf)) do
            pcall(vim.api.nvim_win_close, win, true)
          end
          if vim.api.nvim_buf_is_valid(args.buf) then
            vim.api.nvim_buf_delete(args.buf, {})
          end
        end)
      end,
    })
    vim.api.nvim_create_autocmd({ "BufEnter", "TermEnter", "TermOpen", "WinEnter" }, {
      group = group,
      callback = function()
        vim.schedule(function()
          local buf = vim.api.nvim_get_current_buf()
          if vim.bo[buf].filetype ~= "codex" or vim.bo[buf].buftype ~= "terminal" then
            return
          end
          vim.cmd("startinsert")
        end)
      end,
    })
  end,
  keys = {
    {
      "<leader>cx",
      "<cmd>CodexToggle<cr>",
      mode = { "n", "t" },
      desc = "Toggle Codex",
    },
  },
}
