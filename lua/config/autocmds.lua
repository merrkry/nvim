if require('config.platform').mode == 'vscode' then
  return
end

local group = vim.api.nvim_create_augroup('Editor', {})

-- Continue comments with Enter, but leave a blank line with o/O.
vim.api.nvim_create_autocmd('FileType', {
  group = group,
  command = 'setlocal formatoptions+=r formatoptions-=o',
})

vim.api.nvim_create_autocmd('TextYankPost', {
  group = group,
  callback = function()
    vim.hl.hl_op()
  end,
})

vim.api.nvim_create_autocmd('TermOpen', {
  group = group,
  pattern = 'term://*',
  callback = vim.schedule_wrap(function(event)
    if vim.api.nvim_get_current_buf() == event.buf and vim.bo.buftype == 'terminal' then
      vim.cmd.startinsert()
    end
  end),
})
