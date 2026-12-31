local M = {}

local MAXIMUM_SELECTION_LINES = 500
local VISUAL_EXIT_PATTERN = "[vV\x16]*:[^vV\x16]*"

local state = {
  window = nil,
  selection = nil,
}

local function is_file_buffer(buffer)
  return vim.bo[buffer].buftype == "" and vim.api.nvim_buf_get_name(buffer) ~= ""
end

local function track_leaving_window()
  local window = vim.api.nvim_get_current_win()
  if is_file_buffer(vim.api.nvim_win_get_buf(window)) then
    state.window = window
  end
end

local function record_selection()
  local window = vim.api.nvim_get_current_win()
  local buffer = vim.api.nvim_win_get_buf(window)
  if not is_file_buffer(buffer) then
    return
  end
  local start_line = vim.api.nvim_buf_get_mark(buffer, "<")[1]
  local end_line = vim.api.nvim_buf_get_mark(buffer, ">")[1]
  if start_line == 0 or end_line == 0 then
    return
  end
  state.selection = {
    buffer = buffer,
    start_line = math.min(start_line, end_line),
    end_line = math.max(start_line, end_line),
    cursor = vim.api.nvim_win_get_cursor(window),
  }
end

local function active_window()
  local current = vim.api.nvim_get_current_win()
  if is_file_buffer(vim.api.nvim_win_get_buf(current)) then
    return current
  end
  if
    state.window
    and vim.api.nvim_win_is_valid(state.window)
    and is_file_buffer(vim.api.nvim_win_get_buf(state.window))
  then
    return state.window
  end
  return nil
end

local function is_selection_current(window, buffer)
  local selection = state.selection
  if not selection or selection.buffer ~= buffer then
    return false
  end
  local cursor = vim.api.nvim_win_get_cursor(window)
  return cursor[1] == selection.cursor[1] and cursor[2] == selection.cursor[2]
end

function M.get()
  local window = active_window()
  if not window then
    return vim.empty_dict()
  end
  local buffer = vim.api.nvim_win_get_buf(window)
  local context = {
    file = vim.api.nvim_buf_get_name(buffer),
    cursor_line = vim.api.nvim_win_get_cursor(window)[1],
    is_modified = vim.bo[buffer].modified,
  }
  if is_selection_current(window, buffer) then
    local selection = state.selection
    local last_line = math.min(selection.end_line, selection.start_line + MAXIMUM_SELECTION_LINES - 1)
    local lines = vim.api.nvim_buf_get_lines(buffer, selection.start_line - 1, last_line, false)
    context.selection = {
      start_line = selection.start_line,
      end_line = selection.end_line,
      text = table.concat(lines, "\n"),
      is_truncated = last_line < selection.end_line,
    }
  end
  return context
end

function M.json()
  return vim.json.encode(M.get())
end

function M.setup()
  local group = vim.api.nvim_create_augroup("editor_context", { clear = true })
  vim.api.nvim_create_autocmd("WinLeave", { group = group, callback = track_leaving_window })
  vim.api.nvim_create_autocmd(
    "ModeChanged",
    { group = group, pattern = VISUAL_EXIT_PATTERN, callback = record_selection }
  )
end

return M
