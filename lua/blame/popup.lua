local M = {}

local config = require('blame.config')

local ns = vim.api.nvim_create_namespace('BlamePopup')
local state = { win = nil, buf = nil, augroup = nil }

local function setup_close_on_move()
  local base = vim.api.nvim_get_current_buf()
  state.augroup = vim.api.nvim_create_augroup('BlameFloat' .. state.buf, { clear = true })

  vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
    group = state.augroup,
    buffer = base,
    callback = M.close,
  })

  vim.api.nvim_create_autocmd({ 'WinEnter', 'BufEnter' }, {
    group = state.augroup,
    buffer = base,
    callback = function()
      if not M.is_open() then
        return
      end

      local entered_buf = vim.api.nvim_get_current_buf()
      local entered_win = vim.api.nvim_get_current_win()
      if entered_win == state.win and entered_buf == state.buf then
        return
      end

      M.close()
    end,
  })
end

local function apply_highlights(buf, highlights)
  for _, hl in ipairs(highlights) do
    vim.api.nvim_buf_set_extmark(buf, ns, hl.line, hl.col_start, {
      end_col = hl.col_end,
      hl_group = hl.hl_group,
    })
  end
end

function M.close()
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    pcall(vim.api.nvim_win_close, state.win, true)
  end
  if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
    pcall(vim.api.nvim_buf_delete, state.buf, { force = true })
  end
  if state.augroup then
    pcall(vim.api.nvim_del_augroup_by_id, state.augroup)
  end
  state = { win = nil, buf = nil, augroup = nil }
end

function M.is_open()
  return state.win ~= nil and vim.api.nvim_win_is_valid(state.win)
end

function M.focus()
  if M.is_open() then
    pcall(vim.api.nvim_set_current_win, state.win)
    return true
  end
  return false
end

function M.setup()
  vim.api.nvim_set_hl(0, 'BlamePopupLabel', { default = true, link = 'Title' })
  vim.api.nvim_set_hl(0, 'BlamePopupValue', { default = true, link = 'Text' })
  vim.api.nvim_set_hl(0, 'BlamePopupMsg', { default = true, link = 'Text' })
end

function M.open(lines, highlights)
  M.close()

  local popup = config.get().popup
  local buf = vim.api.nvim_create_buf(false, true)

  vim.bo[buf].bufhidden = 'wipe'
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false

  if highlights then
    apply_highlights(buf, highlights)
  end

  local width = 0
  for _, l in ipairs(lines) do
    width = math.max(width, #l)
  end
  width = math.min(width, math.floor(vim.o.columns * popup.max_width_ratio))
  local height = math.min(#lines, math.floor(vim.o.lines * popup.max_height_ratio))

  local win = vim.api.nvim_open_win(buf, false, {
    relative = popup.relative,
    row = popup.row,
    col = popup.col,
    width = width,
    height = height,
    style = popup.style,
    border = popup.border,
  })

  vim.wo[win].wrap = false
  vim.wo[win].winhighlight = 'Normal:NormalFloat'

  for _, key in ipairs({ 'q', '<Esc>', '<CR>' }) do
    vim.keymap.set('n', key, M.close, { buffer = buf, nowait = true, silent = true })
  end

  state.win = win
  state.buf = buf

  setup_close_on_move()
end

return M
