---@type vim.lsp.Config
return {
  settings = {
    ['rust-analyzer'] = {
      checkOnSave = false,
      check = { command = 'clippy' },
      inlayHints = {
        closingBraceHints = { minLines = 8 },
        closureReturnTypeHints = { enable = 'with_block' },
        discriminantHints = { enable = 'fieldless' },
        lifetimeElisionHints = { enable = 'skip_trivial' },
      },
    },
  },
}
