return {
  settings = {
    Lua = {
      completion = { callSnippet = "Replace" },
      diagnostics = { disable = { "missing-fields" } },
      runtime = { version = "LuaJIT" },
      hint = { enable = true, arrayIndex = "Disable" },
      workspace = {
        checkThirdParty = false,
        library = { vim.env.VIMRUNTIME, "${3rd}/luv/library" },
      },
    },
  },
}
