---@type LazySpec
return {
  'stevearc/conform.nvim',
  lazy = false,
  config = function()
    require('conform').setup({
      -- Prefer standalone formatters even for files outside a workspace.
      formatters_by_ft = require('lang').formatters_by_ft,
      default_format_opts = { lsp_format = 'fallback' },
      format_on_save = { timeout_ms = 500 },
      formatters = {
        rustfmt = { options = { default_edition = '2024', nightly = true } },
      },
    })
    vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
  end,
}
