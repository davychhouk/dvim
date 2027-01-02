return {
  "nwiizo/codex.nvim",
  name = "nwiizo-codex.nvim",
  lazy = false,
  opts = {
    selection = {
      keymaps = { ask = "<leader>cxa", edit = "<leader>cxe" },
    },
    terminal = {
      auto_close = false,
      split_width_percentage = 0.375,
    },
  },
  config = function(_, opts)
    local codex = require("codex")
    codex.setup(opts)
    local input_hint = "%{%v:lua.require('codex.terminal')._input_hint()%}"
    local function clear_hint(win)
      local bar = vim.wo[win].winbar
      if vim.startswith(bar, input_hint) then
        local rest = bar:sub(#input_hint + 1)
        vim.wo[win].winbar = vim.startswith(rest, " %<") and rest:sub(4) or rest
      end
    end
    vim.api.nvim_create_autocmd("OptionSet", {
      pattern = "winbar",
      callback = function()
        if vim.b.codex_nvim_terminal then
          clear_hint(0)
        end
      end,
    })
    local subcommand = #require("codex.config").get().cmd + 1
    local hidden, stopping
    local function has_output()
      return hidden and vim.api.nvim_buf_is_valid(hidden) and #vim.fn.win_findbuf(hidden) == 0
    end

    local function replace_hidden(buf)
      if has_output() then
        vim.api.nvim_buf_delete(hidden, {})
      end
      hidden = buf
    end

    vim.api.nvim_create_user_command("Codex", function(args)
      if #args.fargs == 0 and has_output() and not codex.status().bufnr then
        local width = math.floor(vim.o.columns * opts.terminal.split_width_percentage)
        vim.api.nvim_open_win(hidden, true, { split = "right", win = -1, width = width })
        vim.wo.winfixwidth = true
        return
      end
      codex.toggle(args.fargs)
    end, { nargs = "*", desc = "Toggle Codex or restore hidden output" })
    vim.api.nvim_create_user_command("CodexToggle", "Codex", {})
    vim.api.nvim_create_user_command("CodexStop", function()
      stopping = codex.status().bufnr
      codex.stop()
    end, { desc = "Stop Codex session" })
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
        -- A refresh during which-key's input wait can skip OptionSet.
        vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter", "ModeChanged" }, {
          buffer = buf,
          callback = vim.schedule_wrap(function()
            for _, win in ipairs(vim.fn.win_findbuf(buf)) do
              clear_hint(win)
            end
          end),
        })
        local review = event.data.argv[subcommand] == "review"
        if review then
          replace_hidden(nil)
        end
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
            if stopping == buf or (vim.v.event.status == 0 and not review) then
              vim.schedule(function()
                if vim.api.nvim_buf_is_valid(buf) then
                  require("codex.window").hide_buffer_windows(buf)
                  vim.api.nvim_buf_delete(buf, {})
                end
              end)
              return
            end
            if #vim.fn.win_findbuf(buf) == 0 then
              replace_hidden(buf)
            end
            if vim.api.nvim_get_current_buf() == buf then
              vim.cmd.stopinsert()
            end
            vim.bo[buf].bufhidden = "wipe"
            vim.keymap.set({ "n", "t" }, "<C-q>", function()
              local splits = vim.tbl_filter(function(win)
                return vim.api.nvim_win_get_config(win).relative == ""
              end, vim.api.nvim_tabpage_list_wins(0))
              vim.cmd(#splits == 1 and "bwipeout" or "close")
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
