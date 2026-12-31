-- Opens the sketch explorer (github.com/theroymind/go-tix) as a left split on <leader>k. Inside nvim, sketch hides
-- its preview: moving onto a note shows it in the main window, and enter, e, a or > focus it there, through
-- sketch_show below. Set vim.g.sketch_cmd to run a sketch binary that isn't on PATH.

local width = 38
local term

local function toggle()
  term = Snacks.terminal.toggle(vim.g.sketch_cmd or "sketch", {
    cwd = LazyVim.root(),
    win = { position = "left", width = width },
  })
end

-- A window a note can show in: a normal, non-floating window that isn't sketch's.
local function is_main(win)
  return vim.api.nvim_win_is_valid(win)
    and not (term and win == term.win)
    and vim.api.nvim_win_get_config(win).relative == ""
    and vim.bo[vim.api.nvim_win_get_buf(win)].buftype == ""
end

-- The window notes show in: the one used last, else any main one, else a new one right of sketch.
local function main_window()
  local last = vim.fn.win_getid(vim.fn.winnr("#"))
  if is_main(last) then
    return last
  end
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if is_main(win) then
      return win
    end
  end
  local win = vim.api.nvim_open_win(vim.api.nvim_create_buf(false, true), false, { split = "right", win = -1 })
  if term and term.win and vim.api.nvim_win_is_valid(term.win) then
    vim.api.nvim_win_set_width(term.win, width) -- the split above evened the widths out
  end
  return win
end

-- sketch calls this over nvim --remote-expr. It shows the note at path in the main window, moving focus there when
-- focus is set, with the cursor on line when it's above 0. A deleted note isn't opened, and a window holding
-- unsaved edits with 'nohidden' set keeps them and doesn't show the note.
function _G.sketch_show(path, focus, line)
  if vim.fn.filereadable(path) == 0 then
    return
  end
  local win = main_window()
  local ok = pcall(vim.api.nvim_win_call, win, function()
    vim.cmd.edit(vim.fn.fnameescape(path))
  end)
  if not ok then
    return
  end
  if line > 0 then
    local last = vim.api.nvim_buf_line_count(vim.api.nvim_win_get_buf(win))
    vim.api.nvim_win_set_cursor(win, { math.min(line, last), 0 })
  end
  if focus then
    vim.cmd.stopinsert()
    vim.api.nvim_set_current_win(win)
  end
end

return {
  "folke/snacks.nvim",
  keys = {
    { "<leader>k", toggle, desc = "Sketch explorer" },
  },
}
