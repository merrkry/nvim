vim.go.loadplugins = true
dofile('init.lua')
local install = require('ts_install').install({})
if install then
  assert(install:wait(180000), 'Failed to install configured parsers')
end

for _, name in ipairs(require('lang').parsers()) do
  assert(vim.treesitter.language.add(name), 'Cannot load parser: ' .. name)
  assert(vim.treesitter.query.get(name, 'highlights'), 'Missing highlights: ' .. name)
end

assert(vim.lsp.is_enabled('typos_lsp') and vim.lsp.is_enabled('emmylua_ls'))
assert(vim.lsp.is_enabled('clice') and vim.lsp.is_enabled('rust_glancer'))
assert(not vim.lsp.is_enabled('rust_analyzer') and not vim.lsp.is_enabled('clangd'))
assert(vim.deep_equal(vim.tbl_get(vim.lsp.config, 'clice', 'cmd'), { 'clice', 'serve' }))
assert(
  vim.deep_equal(vim.tbl_get(vim.lsp.config, 'rust_glancer', 'cmd'), { 'rust-glancer', 'lsp' })
)
assert(
  vim.tbl_get(
    vim.lsp.config, 'emmylua_ls', 'capabilities', 'textDocument', 'completion', 'completionItem',
    'snippetSupport'
  )
)
assert(
  vim.tbl_get(vim.lsp.config, 'nixd', 'settings', 'nixd', 'formatting', 'command', 1) == 'nixfmt'
)
assert(vim.fn.maparg('gO', 'n') ~= '', 'LSP setup removed the insert-line mapping')
assert(vim.fn.maparg('<C-S>', 'i', false, true).desc:find('Save'))
assert(vim.deep_equal(require('lint').linters_by_ft["yaml.ghaction"], { 'actionlint' }))
assert(vim.deep_equal(require('conform').formatters_by_ft.cpp, { 'clang-format' }))

local tabline = vim.api.nvim_eval_statusline(vim.o.tabline, {
  use_tabline = true,
  highlights = true,
})
assert(
  tabline.highlights[#tabline.highlights].group == 'TabLineFill',
  'Selected tab color extends into unused space'
)

local function highlight(name)
  return vim.api.nvim_get_hl(0, { name = name, link = false })
end

local error_color = highlight('DiagnosticError').fg
vim.o.background = 'light'
vim.o.background = 'dark'
assert(
  highlight('DiagnosticError').fg == error_color, 'Background toggle changed diagnostic colors'
)
assert(
  vim.deep_equal(highlight('@lsp.type.formatSpecifier.rust'), highlight('@punctuation.bracket'))
)
assert(vim.deep_equal(highlight('@lsp.type.variable.rust'), highlight('@variable')))

local pairs_plugin = require('blink.pairs')
assert(pairs_plugin.library_available(), 'Missing blink.pairs library')
pairs_plugin.download = function()
  return require('blink.lib.task').reject('download failed')
end
local ok, err = pcall(require('plugins.ui.blink-pairs').build)
assert(not ok and tostring(err):find('download failed', 1, true))
