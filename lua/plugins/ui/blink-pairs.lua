---@type LazySpec
return {
  {
    'saghen/blink.pairs',
    version = '*',
    dependencies = { 'saghen/blink.lib' },
    build = function()
      require('blink.pairs').download():wait(60000)
    end,
    opts = {
      mappings = { enabled = false },
    },
  },
}
