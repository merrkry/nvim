vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'

require('config.options')
require('config.keymaps')
require('lang').setup()

local opts = require('config.bootstrap')
require('lazy').setup(opts)
require('config.autocmds')
require('config.commands')
if require('config.platform').mode == 'full' then
  require('config.diagnostics')
  require('config.lsp')
end
