return {
  "christoomey/vim-tmux-navigator",
  event = "VeryLazy",
  config = function()
    -- stay in terminal mode when there's no window to move to
    local function nav(dir)
      return function()
        local win = vim.api.nvim_get_current_win()
        vim.cmd("TmuxNavigate" .. dir)
        if vim.api.nvim_get_current_win() ~= win then
          vim.cmd.stopinsert()
        end
      end
    end
    local map = vim.keymap.set
    map("t", "<C-h>", nav("Left"), { desc = "Tmux Navigate Left" })
    map("t", "<C-j>", nav("Down"), { desc = "Tmux Navigate Down" })
    map("t", "<C-k>", nav("Up"), { desc = "Tmux Navigate Up" })
    map("t", "<C-l>", nav("Right"), { desc = "Tmux Navigate Right" })
  end,
}
