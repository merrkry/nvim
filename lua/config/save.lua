local M = {}

-- A noautocmd write skips the watcher for a new file. Run only the native hook.
function M.watch(buf)
  vim.api.nvim_exec_autocmds('BufWritePost', {
    group = 'nvim.autoread',
    buf = buf,
    modeline = false,
  })
end

function M.update()
  if vim.bo.modified then
    vim.cmd('silent noautocmd update')
    M.watch(0)
  end
  vim.cmd.redraw()
end

return M
