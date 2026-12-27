vim.opt.rtp:prepend('.')
require('config.options')

local function filetype(filename)
  return vim.filetype.match({ filename = filename })
end

assert(filetype('C:\\project\\.github\\workflows\\check.yml') == 'yaml.ghaction')
assert(filetype('.github/workflows/check.yaml') == 'yaml.ghaction')
assert(filetype('project/xgithub/workflows/check.yaml') == 'yaml')
assert(filetype('.github/workflows/check.yaml.txt') == 'text')
assert(filetype('values.yaml.enc') == 'yaml')
assert(filetype('values.yml.enc') == 'yaml')
assert(filetype('valuesxymlyenc') ~= 'yaml')

local lang = require('lang')
assert(vim.deep_equal(lang.formatters_by_ft.cpp, { 'clang-format' }))
assert(
  vim.deep_equal(lang.linters_by_ft[filetype('.github/workflows/check.yaml')], { 'actionlint' })
)
assert(vim.list_contains(lang.default_lsps, 'clangd'))
assert(vim.list_contains(lang.default_lsps, 'typos_lsp'))
assert(#lang.default_lsps == #vim.list.unique(lang.default_lsps))
assert(lang.by_ft.typescript.inlayHints == false)
assert(lang.by_ft.python.lineWidth == 88)

for _, ft in ipairs({ 'cls', 'sty' }) do
  assert(vim.treesitter.language.get_lang(ft) == 'latex', 'Missing LaTeX alias for ' .. ft)
end
