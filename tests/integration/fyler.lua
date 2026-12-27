vim.go.loadplugins = true
dofile('init.lua')

local api = vim.api
vim.cmd.edit('init.lua')
local editor = api.nvim_get_current_win()
local function open()
  api.nvim_feedkeys(' e', 'x', false)
  assert(vim.wait(1000, function()
      return vim.bo.filetype == 'fyler_finder' and vim.wo.signcolumn == 'no'
    end), 'Expected Fyler without a sign column')
end

open()
local finder = api.nvim_get_current_win()
local buf = api.nvim_get_current_buf()
local session = vim.fn.tempname()
vim.cmd.mksession(session)
assert(not table.concat(vim.fn.readfile(session), '\n'):find('fyler-file://', 1, true))

api.nvim_set_current_win(editor)
open()
assert(api.nvim_get_current_win() == finder and #api.nvim_tabpage_list_wins(0) == 2)

vim.bo[buf].modified = true
api.nvim_exec_autocmds('SessionLoadPost', {})
assert(api.nvim_buf_is_valid(buf) and vim.bo[buf].modified, 'Session discarded pending file edits')
