return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ols = { mason = false },
      },
    },
  },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "odin" } },
  },
}
