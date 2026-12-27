---@type LazySpec
return {
  'rachartier/tiny-inline-diagnostic.nvim',
  event = 'VeryLazy',
  opts = {
    preset = 'simple',
    hi = { mixing_color = 'CursorLine' },
    blend = { factor = 26 / 255 },
    options = {
      show_code = false,
      use_icons_from_diagnostic = true,
      throttle = 250,
      multilines = {
        enabled = true,
        always_show = true,
        trim_whitespaces = true,
        severity = { vim.diagnostic.severity.ERROR },
      },
      overflow = { mode = 'oneline' },
      -- Include nvim-lint diagnostics in buffers without an LSP client.
      overwrite_events = { 'DiagnosticChanged' },
    },
  },
  keys = {
    {
      '<localleader>D',
      function()
        require('tiny-inline-diagnostic').toggle()
      end,
      desc = 'Toggle inline diagnostics',
    },
  },
}
