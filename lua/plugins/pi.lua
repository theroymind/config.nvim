local VISUAL_MODE_PATTERN = "^[vV\22]"
local ESCAPE = vim.keycode("<Esc>")
local PANEL_WIDTH = 0.35

local function toggle_pi()
  if vim.fn.mode():match(VISUAL_MODE_PATTERN) then
    vim.cmd.normal({ ESCAPE, bang = true })
  end
  Snacks.terminal.toggle("pi", {
    cwd = LazyVim.root(),
    win = {
      position = "right",
      width = PANEL_WIDTH,
      keys = {
        hide_pi = { "<c-q>", "hide", mode = { "n", "t" }, desc = "Hide pi" },
      },
    },
  })
end

return {
  "folke/snacks.nvim",
  keys = {
    { "<leader>ap", toggle_pi, mode = { "n", "v" }, desc = "Toggle pi" },
  },
}
