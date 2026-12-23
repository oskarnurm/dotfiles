-- require("vim._core.ui2").enable({})

-- Define config table to be able to pass data between scripts
-- It is a global variable which can be use both as `_G.Config` and `Config`
_G.Config = {}

-- Define custom `vim.pack.add()` hook helper. Plugin data is passed as
-- argument to the callback. See `:h vim.pack-events`.
-- If any plugin requires installation hooks, add them after this function
-- and before the first `vim.pack.add()` call
Config.on_packchanged = function(plugin_name, kinds, callback, desc)
  local f = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if not (name == plugin_name and vim.tbl_contains(kinds, kind)) then return end
    if not ev.data.active then vim.cmd.packadd(plugin_name) end
    callback(ev.data)
  end
  Config.autocmd("PackChanged", "*", f, desc)
end

-- Define custom autocommand group and helper to create an autocommand.
local gr = vim.api.nvim_create_augroup("custom-config", { clear = true })
Config.autocmd = function(event, pattern, callback, desc)
  local opts = { group = gr, pattern = pattern, callback = callback, desc = desc }
  vim.api.nvim_create_autocmd(event, opts)
end

vim.pack.add({ "https://github.com/nvim-mini/mini.nvim" })

-- Loading helpers used to organize config into fail-safe parts. Example usage:
-- - `now` - execute immediately. Use for what must be executed during startup.
--   Like colorscheme, statusline, tabline, dashboard, etc.
-- - `later` - execute a bit later. Use for things not needed during startup.
-- - `now_if_args` - use only if needed during startup when Neovim is started
--   like `nvim -- path/to/file`, but otherwise delaying is fine.
-- - Others are better used only if the above is not enough for good performance.
--   Use only if you are comfortable with adding complexity to your config:
--   - `on_event` - execute once on a first matched event. Like "delay until
--     first Insert mode enter": `on_event('InsertEnter', function() ... end)`.
--   - `on_filetype` - execute once on a first matched filetype. Like "delay
--     until first Lua file": `on_filetype('lua', function() ... end)`.
local misc = require("mini.misc")
Config.now = function(f) misc.safely("now", f) end
Config.later = function(f) misc.safely("later", f) end
Config.now_if_args = vim.fn.argc(-1) > 0 and Config.now or Config.later
Config.on_event = function(ev, f) misc.safely("event:" .. ev, f) end
Config.on_filetype = function(ft, f) misc.safely("filetype:" .. ft, f) end

Config.autocmd("TermRequest", nil, function(ev)
  local val, n = string.gsub(ev.data.sequence, "\027]7;file://[^/]*", "")
  if n > 0 then
    -- OSC 7: dir-change
    local dir = val
    if vim.fn.isdirectory(dir) == 0 then
      vim.notify("invalid dir: " .. dir)
      return
    end
    vim.b[ev.buf].osc7_dir = dir
    if vim.api.nvim_get_current_buf() == ev.buf then vim.cmd.lcd(dir) end
  end
end, "Handles OSC 7 dir change requests")
