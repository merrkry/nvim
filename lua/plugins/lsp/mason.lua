---@type LazySpec
return {
  { 'mason-org/mason.nvim', opts = {} },
  {
    'mason-org/mason-lspconfig.nvim',
    cmd = { 'LspInstall', 'LspUninstall' },
    dependencies = { 'mason-org/mason.nvim', 'neovim/nvim-lspconfig' },
    opts = { automatic_enable = false },
  },
}
