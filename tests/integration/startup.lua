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

local pairs_plugin = require('blink.pairs')
assert(pairs_plugin.library_available(), 'Missing blink.pairs library')
pairs_plugin.download = function()
  return require('blink.lib.task').reject('download failed')
end
local ok, err = pcall(require('plugins.ui.blink-pairs')[1].build)
assert(not ok and tostring(err):find('download failed', 1, true))
