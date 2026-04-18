# blame.nvim

Show git blame for the current line in a small floating popup.

## Features

- Show commit hash, author, date and commit message body for the current line using `git blame` and `git show`.
- Lightweight, non‑modal floating popup that closes when you move the cursor or leave the buffer/window.

## Installation

Using packer.nvim:

```lua
use {
  'kuzb/blame.nvim',
  config = function()
    require('blame').setup()

    vim.keymap.set('n', '<space>lb', require('blame').open, {
      noremap = true,
      desc = 'Line blame',
    })
  end
}
```

## Usage

- Move the cursor to the line you want to inspect and run `:lua require('blame').open()`.
- The popup displays the commit info for that line. Close it with `q`, `<Esc>`, or `<CR>`. It also closes automatically when you move the cursor or leave the buffer/window.

## Configuration

Example configuration with optional options:

```lua
require('blame').setup({
  popup = {
    relative = 'cursor',
    row = 1,
    col = 0,
    max_width_ratio = 0.8,
    max_height_ratio = 0.6,
    style = 'minimal',
    border = 'single',
  },
})
```

## Highlight groups

The plugin defines these highlight groups:

- `BlamePopupLabel` (linked to `Title`)
- `BlamePopupValue` (linked to `Text`)
- `BlamePopupMsg` (linked to `Text`)

You may override them, for example:

```lua
vim.api.nvim_set_hl(0, 'BlamePopupLabel', { link = 'Constant' })
```
