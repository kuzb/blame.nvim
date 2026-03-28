local M = {}

local uv = vim.uv or vim.loop

local root_cache = {}

local function is_git_root(dir)
  if root_cache[dir] == nil then
    root_cache[dir] = uv.fs_stat(dir .. '/.git') ~= nil
  end
  return root_cache[dir]
end

local function get_root(path)
  path = vim.fs.normalize(path)
  if is_git_root(path) then
    return path
  end
  for dir in vim.fs.parents(path) do
    if is_git_root(dir) then
      return dir
    end
  end
  return nil, 'not a git repository'
end

local function run(cwd, args)
  local cmd = vim.list_extend({ 'git', '-C', cwd }, args)
  local out = vim.fn.systemlist(cmd)
  if vim.v.shell_error ~= 0 then
    return nil, table.concat(out, '\n')
  end
  return out
end

local function relative_path(root, filepath)
  local abs = vim.fn.fnamemodify(filepath, ':p')
  if abs:sub(1, #root) == root then
    local rel = abs:sub(#root + 2)
    return rel ~= '' and rel or '.'
  end
  return abs
end

function M.get_commit_for_line(bufnr, lnum)
  local filepath = vim.api.nvim_buf_get_name(bufnr)
  if filepath == '' then
    return nil, 'buffer has no name'
  end

  local root, root_err = get_root(vim.fn.fnamemodify(filepath, ':h'))
  if not root then
    return nil, root_err
  end

  local path = relative_path(root, filepath)
  local blame_out, blame_err = run(root, { 'blame', '-L', lnum .. ',' .. lnum, '--porcelain', '--', path })
  if not blame_out or #blame_out == 0 then
    return nil, 'git blame failed: ' .. (blame_err or 'no output')
  end

  local sha = blame_out[1]:match('^(%w+)')
  if not sha then
    return nil, 'could not parse blame output'
  end
  if sha:match('^0+$') then
    return { sha = sha, uncommitted = true }
  end

  local show_out, show_err = run(root, { 'show', '--no-patch', '--format=%H%n%an%n%ae%n%ad%n%B', sha })
  if not show_out then
    return nil, 'git show failed: ' .. (show_err or '')
  end

  return {
    sha = show_out[1] or sha,
    author = show_out[2] or '',
    email = show_out[3] or '',
    date = show_out[4] or '',
    message = vim.list_slice(show_out, 5) or {},
  }
end

function M.make_lines(commit)
  if commit.uncommitted then
    return { 'Not committed yet' }, {}
  end

  local lines = {}
  local highlights = {}

  local headers = {
    { label = 'Commit:', text = commit.sha },
    { label = 'Author:', text = commit.author .. ' <' .. commit.email .. '>' },
    { label = 'Date:',   text = commit.date },
  }

  local label_width = 8
  for _, h in ipairs(headers) do
    local row = #lines
    local padded = h.label .. (' '):rep(label_width - #h.label)
    local line = padded .. h.text

    table.insert(lines, line)
    table.insert(highlights, { line = row, col_start = 0, col_end = #padded, hl_group = 'BlamePopupLabel' })
    table.insert(highlights, { line = row, col_start = #padded, col_end = #line, hl_group = 'BlamePopupValue' })
  end

  table.insert(lines, '')

  for _, m in ipairs(commit.message or {}) do
    table.insert(highlights, { line = #lines, col_start = 0, col_end = #m, hl_group = 'BlamePopupMsg' })
    table.insert(lines, m)
  end

  return lines, highlights
end

return M
