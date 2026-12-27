local lang = require('lang')

---@type LazySpec
return {
  {
    'wrap-guides.nvim',
    dev = true,
    main = 'wrap_guides',
    lazy = false,
    opts = {
      ---@param buf integer
      widths = function(buf)
        local ft = vim.bo[buf].filetype
        local config = lang.by_ft[ft]
        return config and config.lineWidth or 100
      end,
    },
  },
  {
    'ts-install.nvim',
    dev = true,
    main = 'ts_install',
    dependencies = { 'nvim-treesitter/nvim-treesitter' },
    opts = {
      vscode = require('config.platform').mode == 'vscode',
      ensure_installed = {
        'bash',
        'comment',
        'diff',
        'lua',
        'luadoc',
        'query',
        'regex',
        'vim',
        'vimdoc',
      },
      for_filetype = function(ft)
        local entry = lang.by_ft[ft]
        return entry and entry.treesitter
      end,
    },
  },
}
