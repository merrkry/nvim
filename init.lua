vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'

-- Neovim caches its backend on first clipboard access.
require('config.clipboard')
require('config.options')
local opts = require('config.bootstrap')
require('lazy').setup(opts)
require('config.commands')
require('config.keymaps')
if not vim.g.vscode then
  require('config.diagnostics')
  require('config.lsp')
end
