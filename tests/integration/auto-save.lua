vim.opt.rtp:prepend(vim.fn.stdpath('data') .. '/lazy/auto-save.nvim')
vim.opt.rtp:prepend('.')
vim.cmd.runtime('plugin/autoread.lua')
require('plugins.tools.auto-save')[1].config()

local function edit(ft)
  local path = vim.fn.tempname()
  vim.cmd.edit(path)
  vim.bo.filetype = ft
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { ft })
  return path
end

vim.o.hidden = true
local commit = edit('gitcommit')
local text = edit('text')
vim.api.nvim_exec_autocmds('FocusLost', {})
assert(vim.fn.readfile(text)[1] == 'text')
assert(vim.fn.filereadable(commit) == 0, 'Auto-save wrote an excluded commit message')
vim.fn.writefile({ 'external edit' }, text)
assert(vim.wait(2000, function()
    return vim.api.nvim_get_current_line() == 'external edit'
  end), 'Auto-save did not start autoread for a new file')
