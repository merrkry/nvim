vim.opt.rtp:append('after')

local settings = vim.tbl_get(vim.lsp.config, 'nixd', 'settings', 'nixd')
assert(settings, 'nixd requests the nixd section of workspace/configuration')
assert(settings.nixpkgs.expr:find('nixpkgs', 1, true))
assert(vim.deep_equal(settings.formatting.command, { 'nixfmt' }))

for _, name in ipairs(
  { 'clangd', 'gopls', 'lua_ls', 'nixd', 'rust_analyzer', 'texlab', 'tinymist', 'vtsls' }
) do
  assert(vim.lsp.config[name], 'Missing LSP config: ' .. name)
end
assert(#vim.lsp.get_clients() == 0)
