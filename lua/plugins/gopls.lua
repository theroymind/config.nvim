return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      gopls = {
        settings = {
          gopls = {
            hints = {
              constantValues = false,
              compositeLiteralTypes = false,
              assignVariableTypes = false,
            },
          },
        },
      },
    },
  },
}
