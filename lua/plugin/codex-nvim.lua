return {
  "nwiizo/codex.nvim",
  name = "nwiizo-codex.nvim",
  lazy = false,
  opts = {
    selection = {
      keymaps = { ask = "<leader>cxa", edit = "<leader>cxe" },
    },
    terminal = {
      split_width_percentage = 0.375,
    },
  },
  config = function(_, opts)
    local codex = require("codex")
    codex.setup(opts)
    vim.api.nvim_create_user_command("Codex", function(args)
      -- The plugin releases completed reviews even when their output is hidden.
      if #args.fargs == 0 and not codex.status().bufnr then
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          if vim.b[buf].codex_output and #vim.fn.win_findbuf(buf) == 0 then
            local width = math.floor(vim.o.columns * opts.terminal.split_width_percentage)
            vim.api.nvim_open_win(buf, true, { split = "right", win = -1, width = width })
            vim.wo.winfixwidth = true
            return
          end
        end
      end
      codex.toggle(args.fargs)
    end, { nargs = "*", desc = "Toggle Codex or restore hidden review output" })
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
        local enter = vim.api.nvim_create_autocmd("WinEnter", {
          buffer = buf,
          command = "startinsert",
        })
        vim.api.nvim_create_autocmd("TermClose", {
          buffer = buf,
          once = true,
          callback = function()
            vim.api.nvim_del_autocmd(enter)
            vim.b[buf].codex_output = true
            vim.bo[buf].bufhidden = "wipe"
            vim.keymap.set({ "n", "t" }, "<C-q>", function()
              vim.cmd(vim.fn.winnr("$") == 1 and "bwipeout" or "close")
            end, { buffer = buf, desc = "Close Codex Output" })
          end,
        })
      end,
    })
  end,
  keys = {
    { "<leader>cxa", "<cmd>CodexAsk<cr>", desc = "Ask Codex About File" },
    { "<leader>cxb", "<cmd>CodexAdd<cr>", desc = "Add Current File to Codex" },
    { "<leader>cxb", ":<C-u>CodexAddVisual<cr>", mode = "x", desc = "Add Selection to Codex" },
    { "<leader>cxC", "<cmd>CodexContinue<cr>", desc = "Continue Latest Codex Session" },
    { "<leader>cxd", "<cmd>CodexDiff<cr>", desc = "Show Git Diff" },
    { "<leader>cxf", "<cmd>CodexFocus<cr>", desc = "Focus Codex" },
    { "<leader>cxp", "<cmd>CodexPrompt<cr>", desc = "Prompt Codex" },
    { "<leader>cxr", "<cmd>CodexResume<cr>", desc = "Resume Codex Session" },
    { "<leader>cxs", ":<C-u>CodexSendVisual<cr>", mode = "x", desc = "Send Selection to Codex" },
    { "<leader>cxv", "<cmd>CodexReview<cr>", desc = "Review Changes with Codex" },
    { "<leader>cxx", "<cmd>Codex<cr>", mode = { "n", "t" }, desc = "Toggle Codex" },
  },
}
