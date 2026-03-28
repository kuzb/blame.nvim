local M = {}

local defaults = {
  popup = {
    relative = 'cursor',
    row = 1,
    col = 0,
    max_width_ratio = 0.8,
    max_height_ratio = 0.6,
    style = 'minimal',
    border = 'single',
  },
}

M.values = vim.deepcopy(defaults)

function M.setup(opts)
  M.values = vim.tbl_deep_extend('force', vim.deepcopy(defaults), opts or {})
end

function M.get()
  return M.values
end

return M
