---@class LangEntry
---@field ft          string[]
---@field lsp?        string[]
---@field formatters? string[]
---@field linters?    string[]
---@field inlayHints? boolean
---@field lineWidth?  integer | integer[]
---@field treesitter? false | string[]    Extra parsers for injections, or false to opt out.

---@type LangEntry[]
local languages = {
  {
    ft = { 'c', 'cpp' },
    lsp = { 'clice' },
    formatters = { 'clang-format' },
  },
  -- roslyn.nvim starts its own server.
  { ft = { 'cs' }, lineWidth = 120 },
  { ft = { 'css' }, formatters = { 'oxfmt' }, lineWidth = 100 },
  { ft = { 'csv' }, treesitter = false },
  -- goimports sometimes deletes used imports.
  { ft = { 'go' }, lsp = { 'gopls' }, formatters = { 'gofumpt' } },
  { ft = { 'java' }, lineWidth = 120 },
  {
    ft = { 'javascript', 'typescript' },
    lsp = { 'vtsls' },
    inlayHints = false,
  },
  { ft = { 'json', 'jsonc' }, lsp = { 'jsonls' }, formatters = { 'oxfmt' }, lineWidth = 100 },
  { ft = { 'kdl' }, formatters = { 'kdlfmt' } },
  {
    ft = { 'lua' },
    lsp = { 'emmylua_ls' },
    formatters = { 'luafmt' },
    lineWidth = 100,
  },
  {
    ft = { 'markdown' },
    formatters = { 'oxfmt' },
    lineWidth = 100,
    treesitter = { 'markdown_inline', 'html', 'yaml' },
  },
  { ft = { 'meson' }, lsp = { 'mesonlsp' } },
  { ft = { 'nix' }, lsp = { 'nixd' }, formatters = { 'nixfmt' }, linters = { 'statix' } },
  {
    ft = { 'python' },
    lsp = { 'ruff', 'zuban' },
    formatters = { 'ruff_format', 'ruff_organize_imports' },
    lineWidth = 88,
  },
  {
    ft = { 'rust' },
    lsp = { 'rust_glancer' },
    formatters = { 'rustfmt' },
    linters = { 'clippy' },
    lineWidth = 100,
  },
  { ft = { 'sh' }, lsp = { 'bashls' }, formatters = { 'shfmt' } },
  {
    ft = { 'bib', 'cls', 'sty', 'tex' },
    lsp = { 'texlab' },
    formatters = { 'tex-fmt' },
    lineWidth = 80,
  },
  { ft = { 'toml' }, lsp = { 'taplo' }, formatters = { 'taplo' } },
  { ft = { 'typst' }, lsp = { 'tinymist' }, formatters = { 'typstyle' }, lineWidth = 80 },
  { ft = { 'yaml' }, formatters = { 'oxfmt' }, lineWidth = 100 },
  { ft = { 'yaml.ghaction' }, linters = { 'actionlint' } },
  { ft = { 'zig' }, lsp = { 'zls' }, lineWidth = 100 },
}

local M = {
  default_lsps = { 'typos_lsp' },
  treesitter_excludes = {},
  ---@type table<string, LangEntry>
  by_ft = {},
  formatters_by_ft = {},
  linters_by_ft = {},
}

for _, entry in ipairs(languages) do
  vim.list_extend(M.default_lsps, entry.lsp or {})
  for _, ft in ipairs(entry.ft) do
    assert(not M.by_ft[ft], 'Duplicate filetype: ' .. ft)
    M.by_ft[ft] = entry
    if entry.treesitter == false then
      table.insert(M.treesitter_excludes, ft)
    end
    M.formatters_by_ft[ft] = entry.formatters
    M.linters_by_ft[ft] = entry.linters
  end
end
M.default_lsps = vim.list.unique(M.default_lsps)

function M.setup()
  vim.filetype.add({
    pattern = {
      ['.*/%.github/workflows/.*%.ya?ml'] = 'yaml.ghaction',
      ['.*%.ya?ml%.enc'] = 'yaml',
    },
  })
  vim.treesitter.language.register('latex', { 'cls', 'sty' })
end

-- Resolve aliases only after nvim-treesitter has registered its filetypes.
---@return string[]
function M.parsers()
  local parsers = { 'bash', 'comment', 'diff', 'lua', 'luadoc', 'query', 'regex', 'vim', 'vimdoc' }
  for ft, entry in vim.spairs(M.by_ft) do
    if entry.treesitter ~= false then
      table.insert(parsers, vim.treesitter.language.get_lang(ft))
      vim.list_extend(parsers, entry.treesitter or {})
    end
  end
  return vim.list.unique(parsers)
end

return M
