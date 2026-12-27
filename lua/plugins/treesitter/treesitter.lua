---@type LazySpec
return {
  'nvim-treesitter/nvim-treesitter',
  cond = true,
  branch = 'main',
  build = function()
    assert(require('nvim-treesitter').update():wait(300000), 'Tree-sitter update failed')
  end,
  lazy = false,
}
