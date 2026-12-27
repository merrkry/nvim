---@type LazySpec
return {
  {
    'MeanderingProgrammer/render-markdown.nvim',
    dependencies = {
      'nvim-treesitter/nvim-treesitter',
    },
    -- Lazy FileType replay runs the built-in Markdown mapping cleanup twice.
    lazy = false,
    ---@module 'render-markdown'
    ---@type render.md.UserConfig
    opts = {
      render_modes = true,
      latex = {
        enabled = false,
      },
    },
  },
}
