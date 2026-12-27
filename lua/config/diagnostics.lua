---@type vim.diagnostic.Opts
local options = {
  severity_sort = true,
  float = { source = true },
  underline = { severity = vim.diagnostic.severity.ERROR },
  signs = {
    -- Read by tiny-inline-diagnostic.nvim and statuscolumn.
    text = {
      [vim.diagnostic.severity.ERROR] = '󰅚',
      [vim.diagnostic.severity.WARN] = '󰀪',
      [vim.diagnostic.severity.INFO] = '󰋽',
      [vim.diagnostic.severity.HINT] = '󰌶',
    },
  },
  virtual_text = false,
  update_in_insert = false,
}
vim.diagnostic.config(options)

vim.keymap.set('n', '<leader>d', function()
  Snacks.picker.pick('diagnostics_buffer')
end, { desc = 'Open diagnostics picker' }
)

vim.keymap.set('n', '<leader>D', function()
  Snacks.picker.pick('diagnostics')
end, { desc = 'Open workspace diagnostics picker' }
)
