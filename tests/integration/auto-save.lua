vim.opt.rtp:prepend(vim.fn.stdpath('data') .. '/lazy/auto-save.nvim')
vim.opt.rtp:prepend('.')
vim.cmd.runtime('plugin/autoread.lua')
require('plugins.tools.auto-save').config()

local function edit(ft, suffix, buftype)
  local path = vim.fn.tempname() .. (suffix or '')
  vim.cmd.edit(path)
  vim.bo.filetype = ft
  vim.bo.buftype = buftype or ''
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { ft })
  return path
end

local attempts = {}
vim.api.nvim_create_autocmd('User', {
  pattern = 'AutoSaveWritePre',
  callback = function(event)
    table.insert(attempts, vim.api.nvim_buf_get_name(event.data.saved_buffer))
  end,
})

vim.o.hidden = true
local commit = edit('gitcommit')
local tree = edit('fyler_finder', '', 'acwrite')
local text = edit('text', ' (New).txt')
vim.api.nvim_exec_autocmds('FocusLost', {})
assert(vim.fn.filereadable(text) == 1, 'Skipped an ordinary file because of its name')
assert(vim.fn.readfile(text)[1] == 'text')
assert(not vim.list_contains(attempts, tree), 'Auto-save attempted to write an acwrite buffer')
assert(vim.fn.filereadable(commit) == 0, 'Auto-save wrote an excluded commit message')
vim.fn.writefile({ 'external edit' }, text)
assert(vim.wait(2000, function()
    return vim.api.nvim_get_current_line() == 'external edit'
  end), 'Auto-save did not start autoread for a new file')
