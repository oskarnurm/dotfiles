-- Highlight when yanking text
Config.autocmd("TextYankPost", nil, function() vim.hl.hl_op() end, "Highlight on yank")

-- Don't auto-wrap comments and don't insert comment leader after hitting 'o'.
-- Do on `FileType` to always override these changes from filetype plugins.
Config.autocmd(
  "FileType",
  nil,
  function() vim.cmd("setlocal formatoptions-=c formatoptions-=o") end,
  "Better formatoptions"
)

-- Start wildcard expansion in the command-line, using the behavior
-- defined by the 'wildmode' and 'wildoptions' settings.
Config.autocmd("CmdlineChanged", { ":", "/", "?" }, function() vim.fn.wildtrigger() end)

-- Go to last location when opening a buffer
Config.autocmd("BufReadPost", nil, function(ev)
  local exclude = { "gitcommit" }
  local buf = ev.buf
  if vim.tbl_contains(exclude, vim.bo[buf].filetype) or vim.b[buf].lazyvim_last_loc then return end
  vim.b[buf].lazyvim_last_loc = true
  local mark = vim.api.nvim_buf_get_mark(buf, '"')
  local lcount = vim.api.nvim_buf_line_count(buf)
  if mark[1] > 0 and mark[1] <= lcount then pcall(vim.api.nvim_win_set_cursor, 0, mark) end
end, "Go to last loc in buffer")

-- :find uses fd (respects .gitignore) with fuzzy matching
local files_cache
vim.o.findfunc = function(arg, _)
  files_cache = files_cache or vim.fn.systemlist("fd --type f --follow --hidden --exclude .git")
  -- files_cache = files_cache or vim.fn.systemlist("rg --files --hidden --glob=!.git")
  return arg == "" and files_cache or vim.fn.matchfuzzy(files_cache, arg)
end
Config.autocmd("CmdlineLeave", ":", function() files_cache = nil end, "Reset :find file cache")

-- Auto-select first match for :e and :b
-- Config.autocmd("CmdlineLeavePre", ":", function()
--   local info = vim.fn.cmdcomplete_info()
--   if not info.matches or #info.matches == 0 or info.selected ~= -1 then return end
--   local cmd = vim.fn.getcmdline():match("^%s*(%a+)%s")
--   if cmd == "e" or cmd == "edit" or cmd == "b" or cmd == "buffer" then
--     vim.fn.setcmdline(cmd .. " " .. info.matches[1])
--   end
-- end, "Auto select first match for :e and :b")
--
--
-- Auto-select first match in cmdline for :find, :b and :e
Config.autocmd("CmdlineLeavePre", ":", function()
  local info = vim.fn.cmdcomplete_info()
  if info.matches and #info.matches > 0 and info.selected == -1 then
    local cmd = vim.fn.getcmdline()
    if cmd:match("^find") or cmd:match("^b") or cmd:match("^e") then
      vim.fn.setcmdline(cmd:match("^(%w+)%s") .. " " .. info.matches[1])
    end
  end
end, "Auto select first match in cmdline")

-- Wrap and check for spell in text filetypes
local filetypes = { "text", "plaintex", "typst", "gitcommit", "markdown" }
Config.autocmd("FileType", filetypes, function()
  vim.opt_local.wrap = true
  vim.opt_local.spell = true
end, "Wrap and check for spell in text filetypes")

-- Auto create dir when saving a file, in case some intermediate directory does not exist
Config.autocmd("BufWritePre", nil, function(event)
  if event.match:match("^%w%w+:[\\/][\\/]") then return end
  local file = vim.uv.fs_realpath(event.match) or event.match
  vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
end, "Create missing dir")
