---@type LazySpec
return {
  'max397574/better-escape.nvim',
  cond = require('config.platform').mode ~= 'vscode',
  event = { 'InsertEnter', 'TermEnter' },
  opts = {
    timeout = 100,
    default_mappings = false,
    mappings = {
      i = { j = { k = '<Esc>' } },
      t = { j = { k = '<C-\\><C-n>' } },
    },
  },
}
