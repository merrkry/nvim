vim.opt.rtp:prepend('.')
vim.cmd.runtime('plugin/autoread.lua')
require('config.keymaps')

local writes = 0
vim.api.nvim_create_autocmd({ 'BufWritePre', 'BufWritePost' }, {
  callback = function()
    writes = writes + 1
  end,
})
local path = vim.fn.tempname()
vim.cmd.edit(path)
vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'first save' })
vim.api.nvim_feedkeys(vim.keycode('<C-s>'), 'x', false)
assert(vim.fn.readfile(path)[1] == 'first save' and writes == 0)
vim.fn.writefile({ 'external edit' }, path)
assert(vim.wait(2000, function()
    return vim.api.nvim_get_current_line() == 'external edit'
  end), 'Ctrl-S did not start autoread for a new file')
