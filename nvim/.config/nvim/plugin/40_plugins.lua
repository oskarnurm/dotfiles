local add = vim.pack.add
local now, now_if_args, later = Config.now, Config.now_if_args, Config.later

now(function()
  require("mini.icons").setup({})
  later(MiniIcons.tweak_lsp_kind) -- Add LSP kind icons. Useful for 'mini.completion'.
end)

-- now(function() add({ "https://github.com/oskarnurm/koda.nvim" }) end)
-- Benchmark with `=MiniMisc.stat_summary(MiniMisc.bench_time(vim.cmd, 1000, 'colorscheme koda'))`
vim.opt.runtimepath:prepend("~/projects/koda.nvim")
require("koda").setup({
  -- theme = { dark = "moss", light = "glade" },

  -- on_highlights = function(hl, _)
  --   if vim.o.background == "light" then
  --     if hl.Function then hl.Function.bold = true end
  --   end
  -- end,
})

vim.cmd("colorscheme koda")
vim.keymap.set("n", "<leader>k", "<cmd>KodaFetch<CR>")

now(function()
  local function diff()
    if MiniStatusline.is_truncated(75) then return "" end
    local s = vim.b.gitsigns_status_dict
    if not s then return "" end
    local parts = {}
    if (s.added or 0) > 0 then table.insert(parts, "%#GitSignsAdd#+" .. s.added) end
    if (s.changed or 0) > 0 then table.insert(parts, "%#GitSignsChange#~" .. s.changed) end
    if (s.removed or 0) > 0 then table.insert(parts, "%#GitSignsDelete#-" .. s.removed) end
    if #parts == 0 then return "" end
    return table.concat(parts, " ") .. "%#MiniStatuslineDevinfo#"
  end

  require("mini.statusline").setup({
    content = {
      active = function()
        local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 120 })
        local git = MiniStatusline.section_git({ trunc_width = 40 })
        local diagnostics = MiniStatusline.section_diagnostics({ trunc_width = 75 })
        local lsp = MiniStatusline.section_lsp({ trunc_width = 75 })
        local filename = MiniStatusline.section_filename({ trunc_width = 140 })
        local fileinfo = MiniStatusline.section_fileinfo({ trunc_width = 120 })
        local location = MiniStatusline.section_location({ trunc_width = 75 })
        local search = MiniStatusline.section_searchcount({ trunc_width = 75 })

        return MiniStatusline.combine_groups({
          { hl = mode_hl, strings = { mode } },
          { hl = "MiniStatuslineDevinfo", strings = { git, diff(), diagnostics, lsp } },
          "%<",
          { hl = "MiniStatuslineFilename", strings = { filename } },
          "%=",
          { hl = "MiniStatuslineFileinfo", strings = { fileinfo } },
          { hl = mode_hl, strings = { search, location } },
        })
      end,
    },
  })
end)

now_if_args(function()
  add({ "https://github.com/stevearc/oil.nvim" })
  require("oil").setup({
    view_options = { show_hidden = true },
    skip_confirm_for_simple_edits = true,
  })
  vim.keymap.set("n", "<leader>o", "<cmd>Oil<CR>")
end)

now_if_args(function()
  add({
    "https://github.com/saghen/blink.lib",
    "https://github.com/saghen/blink.cmp",
  })
  local cmp = require("blink.cmp")
  cmp.build()
  -- cmp.build():pwait()
  cmp.setup()
end)

now_if_args(function()
  add({ "https://github.com/mason-org/mason.nvim" })
  require("mason").setup()
end)

now_if_args(function()
  add({ "https://github.com/neovim/nvim-lspconfig" })
  vim.lsp.enable({
    "basedpyright",
    "bashls",
    "clangd",
    "cssls",
    "gopls",
    "html",
    "jdtls",
    "jsonls",
    "lua_ls",
    "rust_analyzer",
    "tailwindcss",
    "tsc",
    "prismals",
    "emmet_language_server",
    "clojure_lsp",
  })
end)
now_if_args(function()
  local ts_update = function() vim.cmd("TSUpdate") end
  Config.on_packchanged("nvim-treesitter", { "update" }, ts_update, ":TSUpdate")

  add({
    "https://github.com/nvim-treesitter/nvim-treesitter",
    "https://github.com/nvim-treesitter/nvim-treesitter-textobjects",
  })

  local languages = {
    "bash",
    "c",
    "cpp",
    "diff",
    "html",
    "javascript",
    "typescript",
    "tsx",
    "python",
    "json",
    "go",
    "java",
    "rust",
    "comment",
    "gitcommit",
    "embedded_template",
    "prisma",
    "clojure",
    "css",
    "scss",
    "yaml",
    "toml",
    "sql",
    "vim",
  }
  local not_installed = function(lang) return #vim.api.nvim_get_runtime_file("parser/" .. lang .. ".*", false) == 0 end
  local to_install = vim.tbl_filter(not_installed, languages)
  if #to_install > 0 then require("nvim-treesitter").install(to_install) end

  -- Ensure Neovim detects .ejs files correctly
  vim.filetype.add({ extension = { ejs = "ejs" } })
  vim.treesitter.language.register("embedded_template", "ejs")

  -- Enable tree-sitter after opening a file for a target language
  local filetypes = {}
  for _, lang in ipairs(languages) do
    for _, ft in ipairs(vim.treesitter.language.get_filetypes(lang)) do
      table.insert(filetypes, ft)
    end
  end
  local ts_start = function(ev) vim.treesitter.start(ev.buf) end
  Config.autocmd("FileType", filetypes, ts_start, "Start tree-sitter")

  require("nvim-treesitter-textobjects").setup({
    select = {
      lookahead = true,
      selection_modes = {
        ["@parameter.outer"] = "v",
        ["@function.outer"] = "V",
        ["@class.outer"] = "V",
      },
      include_surrounding_whitespace = false,
    },
  })
  -- Tree-sitter textobjects
  local select = require("nvim-treesitter-textobjects.select").select_textobject
  local objects = {
    af = "@function.outer",
    ["if"] = "@function.inner",
    ac = "@class.outer",
    ic = "@class.inner",
    aa = "@parameter.outer",
    ia = "@parameter.inner",
    ao = "@conditional.outer",
    io = "@conditional.inner",
  }
  for lhs, query in pairs(objects) do
    vim.keymap.set({ "x", "o" }, lhs, function() select(query, "textobjects") end, { desc = query })
  end
end)

later(function() add({ "https://github.com/rafamadriz/friendly-snippets" }) end)
later(function() add({ "https://github.com/nvim-lua/plenary.nvim" }) end)
later(function() add({ "https://github.com/tpope/vim-fugitive.git" }) end)

later(function()
  add({ "https://github.com/mbbill/undotree" })
  vim.keymap.set("n", "<leader>u", "<cmd>UndotreeToggle<CR>")
end)

later(function()
  add({ "https://github.com/folke/which-key.nvim" })
  require("which-key").setup({ preset = "helix", icons = { mappings = false } })
end)

later(function() require("mini.extra").setup() end)
later(function() require("mini.misc").setup() end)
later(function() require("mini.jump2d").setup() end)

-- Example usage:
-- - `ci)` - *c*hange *i*inside parenthesis (`)`)
-- - `di(` - *d*elete *i*inside padded parenthesis (`(`)
-- - `yaq` - *y*ank *a*round *q*uote (any of "", '', or ``)
-- - `vif` - *v*isually select *i*inside *f*unction call
-- - `cina` - *c*hange *i*nside *n*ext *a*rgument
-- later(function()
--   local ai = require("mini.ai")
--   ai.setup({
--     custom_textobjects = {
--       f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }),
--       c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }),
--       o = ai.gen_spec.treesitter({
--         a = { "@conditional.outer", "@loop.outer" },
--         i = { "@conditional.inner", "@loop.inner" },
--       }),
--     },
--   })
-- end)

later(function()
  require("mini.pick").setup()
  vim.keymap.set("n", "<leader>f", "<cmd>Pick files<CR>", { desc = "Pick Files" })
  vim.keymap.set("n", "<leader>m", "<cmd>Pick help<CR>", { desc = "Pick Manual" })
  vim.keymap.set("n", "<leader>/", "<cmd>Pick buf_lines<CR>", { desc = "Pick Lines" })
  vim.keymap.set("n", "<leader>g", "<cmd>Pick grep_live<CR>", { desc = "Pick Grep" })
  vim.keymap.set("n", "<leader>h", "<cmd>Pick git_hunks<CR>", { desc = "Pick Hunks" })
  vim.keymap.set("n", "<leader>cs", "<cmd>Pick colorschemes<CR>", { desc = "Pick Colorschemes" })
  vim.keymap.set("n", "<leader>r", "<cmd>Pick resume<CR>", { desc = "Pick Resume" })
  vim.keymap.set("n", "<leader>ss", "<cmd>Pick lsp scope='document_symbol'<CR>", { desc = "Pick Symbols" })
  vim.keymap.set("n", "<leader>sd", "<cmd>Pick diagnostic scope='current'<CR>", { desc = "Pick Diagnostics" })
  vim.keymap.set("n", "<leader>sD", "<cmd>Pick diagnostic scope='all'<CR>", { desc = "Pick Diagnostics All" })
  vim.keymap.set(
    "n",
    "<leader>n",
    function() require("mini.pick").builtin.files({}, { source = { cwd = vim.fn.stdpath("config") } }) end,
    { desc = "Pick Neovim" }
  )
end)

later(function()
  add({ "https://github.com/stevearc/conform.nvim" })
  require("conform").setup({
    format_on_save = { lsp_format = "fallback", timeout_ms = 1000 },
    formatters_by_ft = {
      sh = { "shfmt" },
      clojure = { "cljfmt" },
      lua = { "stylua" },
      python = { "ruff_fix", "ruff_format", "ruff_organize_imports" },
      c = { lsp_format = "prefer" },
      -- java = { "google-java-format" },
      java = { lsp_format = "prefer" },
      xml = { "xmlformatter" },
      cpp = { "clang-format" },
      prisma = { lsp_format = "prefer" },
      javascript = { "prettierd" },
      javascriptreact = { "prettierd" },
      typescript = { "prettierd" },
      typescriptreact = { "prettierd" },
      json = { "prettierd" },
      jsonc = { "prettierd" },
      css = { "prettierd" },
      scss = { "prettierd" },
      html = { "prettierd" },
      markdown = { "prettierd" },
      yaml = { "prettierd" },
    },
  })
  vim.keymap.set("n", "<leader>cf", '<cmd>lua require("conform").format()<CR>', { desc = "Format" })
end)

later(function()
  add({ "https://github.com/lewis6991/gitsigns.nvim.git" })
  require("gitsigns").setup({
    signs = {
      add = { text = "+" },
      change = { text = "~" },
      delete = { text = "_" },
      topdelete = { text = "‾" },
      changedelete = { text = "~" },
    },
    on_attach = function(bufnr)
      local gitsigns = require("gitsigns")

      local function map(mode, l, r, opts)
        opts = opts or {}
        opts.buffer = bufnr
        vim.keymap.set(mode, l, r, opts)
      end

      -- Navigation
      map("n", "]h", function() gitsigns.nav_hunk("next") end, { desc = "Next Hunk" })
      map("n", "[h", function() gitsigns.nav_hunk("prev") end, { desc = "Prev Hunk" })

      -- Visual mode
      map(
        "v",
        "ghs",
        function() gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end,
        { desc = "Hunk Stage/Unstage" }
      )
      map(
        "v",
        "ghr",
        function() gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end,
        { desc = "Hunk Reset" }
      )
      -- Normal mode
      map("n", "ghs", gitsigns.stage_hunk, { desc = "Hunk Stage/Unstage" })
      map("n", "ghr", gitsigns.reset_hunk, { desc = "Hunk Reset" })
      map("n", "ghS", gitsigns.stage_buffer, { desc = "Hunk Stage Buffer" })
      map("n", "ghR", gitsigns.reset_buffer, { desc = "Hunk Reset Buffer" })
      map("n", "ghp", gitsigns.preview_hunk, { desc = "Hunk Preview Line" })
      map("n", "ghb", gitsigns.blame_line, { desc = "Hunk Blame Line" })
      map("n", "ghi", gitsigns.diffthis, { desc = "Hunk Diff Index" })
      map("n", "ghd", function() gitsigns.diffthis("@") end, { desc = "Hunk Diff Commit" })

      -- Toggles
      map("n", "ght", gitsigns.toggle_current_line_blame, { desc = "Toggle blame line" })

      -- Text object
      map({ "o", "x" }, "ih", gitsigns.select_hunk)
    end,
  })
end)

later(function()
  add({ "https://github.com/Vigemus/iron.nvim.git" })

  local iron = require("iron.core")
  local view = require("iron.view")
  local common = require("iron.fts.common")

  iron.setup({
    config = {
      scratch_repl = true,
      repl_definition = {
        sh = { command = { "zsh" } },
        python = {
          -- command = { "python3" },
          command = { "ipython", "--no-autoindent" },
          format = common.bracketed_paste_python,
          block_dividers = { "# %%", "#%%" },
          env = { PYTHON_BASIC_REPL = "1" },
        },
      },
      repl_filetype = function(bufnr, ft) return ft end,
      dap_integration = true,
      repl_open_cmd = view.split.vertical(),
    },
    keymaps = {
      toggle_repl = "<leader>it",
      restart_repl = "<leader>ir",
      visual_send = "<leader>iv",
      send_file = "<leader>if",
      send_line = "<leader>il",
      send_code_block = "<leader>ib",
      send_code_block_and_move = "<leader>in",
      cr = "<leader>i<cr>",
      interrupt = "<leader>i<space>",
      exit = "<leader>iq",
      clear = "<leader>ic",
    },
    highlight = { italic = true },
    ignore_blank_lines = true,
  })
end)

later(function()
  add({ "https://github.com/chentoast/marks.nvim" })
  require("marks").setup()
end)

later(function()
  add({
    "https://github.com/folke/tokyonight.nvim",
  })
  require("tokyonight").setup({
    -- styles = {
    --   comments = { italic = false },
    --   keywords = { italic = false },
    -- },
  })
end)

later(function()
  -- Conjure config must be set before the plugin loads.
  -- vim.g["conjure#log#hud#enabled"] = false -- Disable the floating HUD
  add({ "https://github.com/Olical/conjure" })
end)
