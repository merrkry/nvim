local map = vim.keymap.set

map('n', '<Esc>', '<Cmd>nohlsearch<CR>')
map('n', 'H', 'gT', { remap = true, desc = 'Previous tab' })
map('n', 'L', 'gt', { remap = true, desc = 'Next tab' })

map({ 'n', 'v' }, '<leader>y', '"+y', { desc = 'Yank to clipboard' })
map('n', '<leader>p', '"+p', { desc = 'Paste after cursor from clipboard' })
map('n', '<leader>P', '"+P', { desc = 'Paste before cursor from clipboard' })

local mode = require('config.platform').mode
if mode == 'vscode' then
  return
end

map('n', 'q', '<Nop>')
map('n', 'Q', 'q', { desc = 'Record macro' })
map('n', '<leader>ta', '<Cmd>tabnew<CR>', { desc = 'New tab' })
map('n', '<leader>tx', '<Cmd>tabclose<CR>', { desc = 'Close tab' })
map('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })
map('n', '<leader>k', vim.diagnostic.open_float, { desc = 'Show diagnostics' })

map('n', '<C-s>', require('config.save').update, { desc = 'Save without hooks' })
map({ 'i', 'x' }, '<C-s>', '<Esc><C-s>', { remap = true, desc = 'Save and go to Normal mode' })

-- Counts address real lines, including when relative numbers are visible.
map({ 'n', 'x' }, 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true })
map({ 'n', 'x' }, 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true })
map('n', 'gO', '[<Space>', { remap = true, desc = 'Add empty line above' })
map('n', 'go', ']<Space>', { remap = true, desc = 'Add empty line below' })
map('x', 'g/', '<Esc>/\\%V', { desc = 'Search within selection' })
map('n', 'gV', function()
  return 'g`[' .. vim.fn.getregtype():sub(1, 1) .. 'g`]'
end, { expr = true, desc = 'Select last changed text' }
)

map(mode == 'full' and 'x' or { 'n', 'x' }, 'gy', '"+y', { desc = 'Yank to clipboard' })
map('n', 'gY', '"+y$', { desc = 'Yank to clipboard until end of line' })
map('n', 'gp', '"+p', { desc = 'Paste after cursor from clipboard' })
map({ 'n', 'x' }, 'gP', '"+P', { desc = 'Paste before cursor from clipboard' })
map('x', 'gp', '"+P', { desc = 'Replace selection from clipboard' })

-- Keep Neovim's clear and redraw behavior before reassigning Ctrl-L.
local redraw = vim.fn.maparg('<C-l>', 'n')
map('n', '<C-c>', '<Cmd>silent normal! <C-c><CR>' .. redraw, { desc = 'Stop, clear and redraw' })
for key, direction in pairs({ h = 'Left', j = 'Down', k = 'Up', l = 'Right' }) do
  map('n', '<C-' .. key .. '>', '<C-w>' .. key, { desc = 'Focus window ' .. direction:lower() })
  local alt = '<M-' .. key .. '>'
  local arrow = '<' .. direction .. '>'
  map('i', alt, arrow, { remap = true })
  map('t', alt, arrow)
end
map('c', '<M-h>', '<Left>')
map('c', '<M-l>', '<Right>')
map('n', '<C-Left>', '<C-w><lt>', { desc = 'Decrease width' })
map('n', '<C-Right>', '<C-w>>', { desc = 'Increase width' })
map('n', '<C-Down>', '<C-w>-', { desc = 'Decrease height' })
map('n', '<C-Up>', '<C-w>+', { desc = 'Increase height' })

for key, option in pairs({
  c = 'cursorline',
  C = 'cursorcolumn',
  i = 'ignorecase',
  l = 'list',
  n = 'number',
  r = 'relativenumber',
  s = 'spell',
  w = 'wrap',
}) do
  map(
    'n', '<localleader>' .. key, ('<Cmd>setlocal %s! %s?<CR>'):format(option, option),
    { desc = 'Toggle ' .. option }
  )
end

map('n', '<localleader>b', function()
  vim.o.background = vim.o.background == 'dark' and 'light' or 'dark'
  print(vim.o.background)
end, { desc = 'Toggle background' }
)

map('n', '<localleader>d', function()
  local filter = { bufnr = 0 }
  local enabled = not vim.diagnostic.is_enabled(filter)
  vim.diagnostic.enable(enabled, filter)
  print(enabled and 'diagnostic' or 'nodiagnostic')
end, { desc = 'Toggle buffer diagnostics' }
)

map('n', '<localleader>h', function()
  vim.v.hlsearch = 1 - vim.v.hlsearch
  print(vim.v.hlsearch == 1 and 'hlsearch' or 'nohlsearch')
end, { desc = 'Toggle search highlighting' }
)

if mode == 'full' then
  map('n', '<leader>l', function()
    -- Save all buffers to work with linters that don't rely on stdin,
    -- also triggers format-on-save etc. before linting.
    vim.cmd.wall()

    if vim.bo.filetype == 'rust' then
      vim.cmd.RustLsp({ 'flyCheck', 'run' })
    else
      require('lint').try_lint()
    end
  end, { desc = 'Flycheck' }
  )
  map('x', '<leader>l', function()
    require('conform').format()
  end, { desc = 'Range format' }
  )
end
