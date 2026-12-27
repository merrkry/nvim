---@type LazySpec
return {
  {
    'mfussenegger/nvim-lint',
    lazy = true,
    config = function()
      require('lint').linters_by_ft = require('lang').linters_by_ft
    end,
  },
}
