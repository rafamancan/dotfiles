return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      inlay_hints = { enabled = false },
      servers = {
        -- Applies to every server: no file watching (big Laravel trees).
        ["*"] = {
          capabilities = {
            workspace = { didChangeWatchedFiles = { dynamicRegistration = false } },
          },
        },
      },
    },
  },
}
