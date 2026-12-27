---@type LazySpec
return {
  {
    'saecki/crates.nvim',
    event = { 'BufRead Cargo.toml' },
    tag = 'stable',
    config = function()
      require('crates').setup({
        lsp = {
          enabled = true,
          actions = true,
          completion = true,
          hover = true,
        },
      })
    end,
  },
  {
    'mrcjkb/rustaceanvim',
    version = '*',
    lazy = false,
    config = function()
      vim.g.rustaceanvim = function()
        return {
          server = {
            default_settings = assert(vim.lsp.config["rust_analyzer"]).settings,
          },
        }
      end
    end,
  },
}
