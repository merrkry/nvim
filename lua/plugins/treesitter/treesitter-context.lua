---@type LazySpec
return {
  {
    'nvim-treesitter/nvim-treesitter-context',
    dependencies = { 'nvim-treesitter/nvim-treesitter' },
    event = { 'BufReadPost', 'BufNewFile' },
    opts = {
      mode = 'topline',
      multiwindow = true,
      max_lines = 5,
      multiline_threshold = 1,
      trim_scope = 'inner',
    },
  },
}
