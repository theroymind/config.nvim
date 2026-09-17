return {
  "ThePrimeagen/harpoon",
  branch = "harpoon2",
  dependencies = { "nvim-lua/plenary.nvim" },
  config = function()
    local harpoon = require("harpoon")

    harpoon:setup()

    vim.keymap.set("n", "<leader>a", function()
      harpoon:list():add()
    end, { desc = "Harpoon add file" })
    vim.keymap.set("n", "<C-e>", function()
      harpoon.ui:toggle_quick_menu(harpoon:list())
    end, { desc = "Harpoon menu" })

    for index, key in ipairs({ "<C-h>", "<C-j>", "<C-k>", "<C-l>" }) do
      vim.keymap.set("n", key, function()
        harpoon:list():select(index)
      end, { desc = "Harpoon file " .. index })
      vim.keymap.set("n", "<leader>" .. key, function()
        harpoon:list():replace_at(index)
      end, { desc = "Harpoon replace " .. index })
    end
  end,
}
