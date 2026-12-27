local lang = require('lang')
local mode = require('config.platform').mode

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
    cond = true,
    dev = true,
    main = 'ts_install',
    lazy = false,
    dependencies = { 'nvim-treesitter/nvim-treesitter' },
    opts = function()
      return {
        vscode = mode == 'vscode',
        ensure_installed = lang.parsers(),
        for_filetype = function(ft)
          local entry = lang.by_ft[ft]
          return entry and entry.treesitter
        end,
      }
    end,
  },
}
