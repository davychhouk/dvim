-- Loaded via --cmd (before init.lua); exits non-zero if startup reported any error.
local errors = {}
local last_output = vim.uv.now()

local echo = vim.api.nvim_echo
vim.api.nvim_echo = function(chunks, history, opts)
  last_output = vim.uv.now()
  for _, c in ipairs(chunks) do
    if (opts and opts.err) or c[2] == "ErrorMsg" then
      table.insert(errors, c[1])
    end
  end
  return echo(chunks, history, opts)
end

-- notifier plugins replace vim.notify during startup, so re-wrap after them
local function wrap_notify()
  local notify = vim.notify
  vim.notify = function(msg, level, opts)
    if level and level >= vim.log.levels.ERROR then
      table.insert(errors, msg)
    end
    return notify(msg, level, opts)
  end
end
wrap_notify()

vim.api.nvim_create_autocmd("VimEnter", { once = true, callback = wrap_notify })
vim.api.nvim_create_autocmd("User", { pattern = "VeryLazy", once = true, callback = wrap_notify })

local function finish()
  if vim.v.errmsg ~= "" then
    table.insert(errors, vim.v.errmsg)
  end
  -- `Lazy! install` exits 0 even when a clone fails; _.installed also rejects partial clones.
  for _, plugin in ipairs(require("lazy").plugins()) do
    if not plugin._.installed then
      table.insert(errors, "plugin not installed: " .. plugin.name)
    end
  end
  if #errors > 0 then
    print("startup errors:\n" .. table.concat(errors, "\n") .. "\n")
    vim.cmd.cquit()
  end
  vim.cmd.qall()
end

-- wait for async startup work (e.g. parser builds) to go quiet, capped at 5 min
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    local start = vim.uv.now()
    local timer = assert(vim.uv.new_timer())
    timer:start(
      1000,
      1000,
      vim.schedule_wrap(function()
        local now = vim.uv.now()
        if now - last_output > 10000 or now - start > 300000 then
          timer:stop()
          finish()
        end
      end)
    )
  end,
})
