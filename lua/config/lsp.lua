local lang = require('lang')
local hints = vim.lsp.inlay_hint

vim.keymap.del('n', { 'gra', 'gri', 'grn', 'grr', 'grt', 'grx' })
vim.keymap.del('s', '<C-S>')

-- Reference: https://docs.helix-editor.com/keymap.html
local pickers = {
  { 'gd', 'lsp_definitions', 'Go to definitions' },
  { 'gD', 'lsp_declarations', 'Go to declarations' },
  { 'gy', 'lsp_type_definitions', 'Go to type definitions' },
  { 'gr', 'lsp_references', 'Go to references' },
  { 'gi', 'lsp_implementations', 'Go to implementations' },
  { 'gai', 'lsp_incoming_calls', 'Open incoming calls picker' },
  { 'gao', 'lsp_outgoing_calls', 'Open outgoing calls picker' },
  { '<leader>s', 'lsp_symbols', 'Open document symbol picker' },
  { '<leader>S', 'lsp_workspace_symbols', 'Open workspace symbol picker' },
}
for _, mapping in ipairs(pickers) do
  local key, source, desc = unpack(mapping)
  vim.keymap.set('n', key, function()
    Snacks.picker.pick(source)
  end, { desc = desc }
  )
end

vim.keymap.set('n', '<leader>r', vim.lsp.buf.rename, { desc = 'Rename symbol' })
-- Handled by tiny-code-action.nvim.
-- vim.keymap.set("n", "<leader>a", vim.lsp.buf.code_action, { desc = "Show code actions" })
vim.keymap.set('n', '<leader>A', vim.lsp.codelens.run, { desc = 'Run codelens command' })
-- Same keybinding but set manually to avoid accidentally falling back to `keywordprg`.
vim.keymap.set('n', 'K', vim.lsp.buf.hover, { desc = 'Show hover information' })

vim.keymap.set('n', '<localleader>H', function()
  local filter = { bufnr = 0 }
  local enabled = not hints.is_enabled(filter)
  vim.b.lsp_inlay_hints = enabled
  hints.enable(enabled, filter)
end, { desc = 'Toggle inlay hints' }
)

hints.enable(true)
vim.api.nvim_create_autocmd('FileType', {
  callback = function(event)
    local entry = lang.by_ft[event.match]
    local enabled = vim.b[event.buf].lsp_inlay_hints
    if enabled == nil and entry then
      enabled = entry.inlayHints
    end
    hints.enable(enabled ~= false, { bufnr = event.buf })
  end,
})

-- Highlight `{}` and `{var}` in Rust format strings.
vim.api.nvim_set_hl(0, '@lsp.type.formatSpecifier.rust', { link = '@punctuation.bracket' })
vim.api.nvim_set_hl(0, '@lsp.type.variable.rust', { link = '@variable' })

vim.lsp.config('*', {
  capabilities = require('blink.cmp').get_lsp_capabilities(),
  before_init = function(_, config)
    require('codesettings').with_local_settings(assert(config.name), config)
  end,
})
vim.lsp.log.set_level(vim.log.levels.OFF)
vim.lsp.enable(lang.default_lsps)
