local function press(keys)
  vim.api.nvim_feedkeys(vim.keycode(keys), 'xt', false)
end

local platform = require('config.platform')
assert(platform.os == jit.os)
assert(platform.mode == (vim.g.vscode == 1 and 'vscode' or 'full'))
assert(vim.o.ignorecase and vim.o.smartcase and vim.o.infercase)
assert(vim.fn.maparg(' y', 'n') == '"+y')
vim.cmd.tabnew()
press('H')
assert(vim.fn.tabpagenr() == 1)

if vim.g.vscode == 1 then
  assert(not vim.o.number and not vim.o.relativenumber)
  assert(vim.fn.maparg('j', 'n') == '' and vim.fn.maparg('<C-h>', 'n') == '')
  assert(vim.fn.maparg('q', 'n') == '')
else
  assert(vim.o.number and vim.o.relativenumber and vim.o.wrap)
  vim.bo.filetype = 'lua'
  assert(vim.bo.formatoptions:find('r') and not vim.bo.formatoptions:find('o'))
  assert(vim.go.formatoptions == 'qjl1')

  vim.api.nvim_buf_set_lines(0, 0, -1, false, { string.rep('x', 2 * vim.o.columns), 'b', 'c' })
  press('gg0j')
  assert(vim.fn.line('.') == 1 and vim.fn.col('.') > 1)
  press('2j')
  assert(vim.fn.line('.') == 3)
  press('gg0dj')
  assert(vim.api.nvim_buf_line_count(0) == 1)
  press('2go.')
  assert(vim.api.nvim_buf_line_count(0) == 5)

  local file = vim.fn.tempname()
  vim.api.nvim_buf_set_name(0, file)
  vim.api.nvim_create_autocmd({ 'BufWritePre', 'BufWritePost' }, {
    buffer = 0,
    callback = function()
      error('Ctrl-S must skip write hooks')
    end,
  })
  press('A!<C-s>')
  assert(vim.fn.readfile(file)[1] == 'c!' and not vim.bo.modified)

  assert(vim.fn.writefile({ 'external change' }, file) == 0)
  local reloaded = vim.wait(3000, function()
    return vim.api.nvim_get_current_line() == 'external change'
  end)
  assert(reloaded, 'New file was not reloaded after Ctrl-S')
end
print('ok')
