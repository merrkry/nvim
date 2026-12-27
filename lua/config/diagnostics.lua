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

-- https://github.com/zed-industries/zed/blob/main/assets/themes/one/one.json
vim.api.nvim_set_hl(0, 'DiagnosticError', { fg = '#d07277' })
vim.api.nvim_set_hl(0, 'DiagnosticWarn', { fg = '#dec184' })
vim.api.nvim_set_hl(0, 'DiagnosticInfo', { fg = '#74ade8' })
vim.api.nvim_set_hl(0, 'DiagnosticHint', { fg = '#788ca6' })

vim.keymap.set('n', '<leader>d', function()
  Snacks.picker.pick('diagnostics_buffer')
end, { desc = 'Open diagnostics picker' }
)

vim.keymap.set('n', '<leader>D', function()
  Snacks.picker.pick('diagnostics')
end, { desc = 'Open workspace diagnostics picker' }
)
