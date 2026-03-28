local M = {}

local config = require('blame.config')
local git = require('blame.git')
local popup = require('blame.popup')

function M.setup(opts)
  config.setup(opts)
  popup.setup()
end

function M.close()
  popup.close()
end

function M.open()
  if popup.focus() then
    return
  end

  local bufnr = vim.api.nvim_get_current_buf()
  local lnum = vim.api.nvim_win_get_cursor(0)[1]

  local commit, err = git.get_commit_for_line(bufnr, lnum)
  if not commit then
    vim.notify('blame.nvim: ' .. (err or 'unknown error'), vim.log.levels.WARN)
    return
  end

  local lines, highlights = git.make_lines(commit)
  popup.open(lines, highlights)
end

return M
