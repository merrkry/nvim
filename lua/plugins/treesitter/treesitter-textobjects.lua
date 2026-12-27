-- mini.ai reads this plugin's textobjects queries directly.
---@type LazySpec
return {
  'nvim-treesitter/nvim-treesitter-textobjects',
  cond = true,
  branch = 'main',
  dependencies = { 'nvim-treesitter/nvim-treesitter' },
}
