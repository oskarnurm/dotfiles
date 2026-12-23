local M = {}

-- Key to be used for the terminal buffer
M.config = { toggle_key = "<C-s>" }

function M.setup(opts) M.config = vim.tbl_deep_extend("force", M.config, opts or {}) end

-- Store the previous window ID inside the module
M.state = { prevwid = nil }

function M.toggle(cnt, here)
  if not M.state.prevwid then M.state.prevwid = vim.api.nvim_get_current_win() end

  local b = vim.fn.bufnr("^:shell$")

  -- Edit the :shell buffer in this window.
  if vim.fn.bufexists(b) == 1 and here then
    vim.cmd("buffer " .. b)
    vim.bo[b].buflisted = false
    M.state.prevwid = vim.api.nvim_get_current_win()
    return
  end

  -- Return to previous window, maybe close the :shell tabpage.
  if vim.api.nvim_get_current_buf() == b then
    local tab = vim.fn.tabpagenr()
    local term_prevwid = vim.api.nvim_get_current_win()

    if vim.fn.win_gotoid(M.state.prevwid) == 0 then vim.cmd("wincmd p") end

    -- Close the :shell tabpage if it's the only window in the tabpage.
    if vim.fn.tabpagewinnr(tab, "$") == 1 and vim.fn.tabpagenr() ~= tab then vim.cmd("tabclose " .. tab) end

    if vim.api.nvim_get_current_buf() == b then
      -- Edge-case: :shell buffer showing in multiple windows in curtab.
      local bufs = vim.fn.tabpagebuflist()
      local non_shell_winnr = nil

      for winnr, buf in ipairs(bufs) do
        if buf ~= b then
          non_shell_winnr = winnr
          break
        end
      end

      if non_shell_winnr then
        vim.cmd(non_shell_winnr .. "wincmd w")
      else
        -- Last resort: cleanup stale, empty :shell buffer
        if vim.bo.buftype ~= "terminal" and vim.fn.getline(1) == "" and vim.fn.line("$") == 1 then
          vim.cmd("bwipeout! %")
          M.toggle(cnt, here)
        end
        return
      end
    end

    M.state.prevwid = term_prevwid
    return
  end

  -- Go to existing :shell or create a new one.
  local curwinid = vim.api.nvim_get_current_win()

  if cnt == 0 and vim.fn.bufexists(b) == 1 and vim.fn.winbufnr(M.state.prevwid) == b then
    vim.fn.win_gotoid(M.state.prevwid)
  elseif vim.fn.bufexists(b) == 1 then
    local w = vim.fn.bufwinid(b)

    if cnt == 0 and w > 0 then
      vim.fn.win_gotoid(w)
    else
      local ws = vim.fn.win_findbuf(b)
      if cnt == 0 and #ws > 0 then
        vim.fn.win_gotoid(ws[1])
      else
        vim.cmd(cnt == 0 and "tab split" or (cnt .. "split"))
        vim.cmd("buffer " .. b)
      end
    end

    if vim.bo[b].buftype ~= "terminal" and vim.fn.getbufline(b, 1)[1] == "" and #vim.fn.getbufline(b, 1, "$") == 1 then
      vim.fn.win_gotoid(M.state.prevwid)
      vim.cmd("bwipeout! " .. b)
      M.toggle(cnt, here)
      return
    end
  else
    -- Create new :shell.
    local origbuf = vim.api.nvim_get_current_buf()
    if not here then vim.cmd(cnt == 0 and "tab split" or (cnt .. "split")) end

    vim.cmd("terminal")
    b = vim.api.nvim_get_current_buf()
    vim.bo[b].scrollback = -1

    pcall(vim.api.nvim_buf_set_name, b, ":shell")
    -- Renaming leaves the original term:// buffer behind as the alternate buffer; wipe it.
    local stale = vim.fn.bufnr("#")
    if stale > 0 and stale ~= b then vim.cmd("bwipeout! " .. stale) end

    vim.api.nvim_create_autocmd("VimLeavePre", {
      pattern = "*",
      command = "bwipeout! ^:shell$",
    })

    vim.cmd("let @# = " .. origbuf)

    -- Terminal mode mapping: Note that it explicitly calls M.toggle
    -- By default set to C-s, but users can override what key to use
    -- in the terminal buffer via setup()
    vim.keymap.set("t", M.config.toggle_key, function()
      vim.cmd.stopinsert()
      M.toggle(0, false)
    end, { buffer = b })
  end

  M.state.prevwid = curwinid
  vim.bo[b].buflisted = false
end

return M
