---@type LazySpec
return {
  {
    'm4xshen/hardtime.nvim',
    event = 'VeryLazy',
    dependencies = { 'MunifTanjim/nui.nvim' },
    opts = {
      notification = false,
      disable_mouse = false,
      -- Keep the hints and report without blocking repeated movement or arrow keys.
      restricted_keys = {
        ["h"] = false,
        ["j"] = false,
        ["k"] = false,
        ["l"] = false,
        ["+"] = false,
        ["gj"] = false,
        ["gk"] = false,
        ["<C-M>"] = false,
        ["<C-N>"] = false,
        ["<C-P>"] = false,
      },
      disabled_keys = {
        ["<Up>"] = false,
        ["<Down>"] = false,
        ["<Left>"] = false,
        ["<Right>"] = false,
      },
    },
  },
}
