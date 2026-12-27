---@type vim.lsp.Config
return {
  settings = {
    nixd = {
      nixpkgs = { expr = 'import (builtins.getFlake(toString ./.)).inputs.nixpkgs { }' },
      formatting = { command = { 'nixfmt' } },
    },
  },
}
