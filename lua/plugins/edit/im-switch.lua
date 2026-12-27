---@type LazySpec
return {
  'drop-stones/im-switch.nvim',
  cond = true,
  dependencies = { { 'nvim-lua/plenary.nvim', cond = true } },
  event = 'VeryLazy',
  opts = {
    linux = {
      default_im = 'keyboard-us',
      get_im_command = { 'fcitx5-remote', '-n' },
      set_im_command = { 'fcitx5-remote', '-s' },
    },
    wsl2 = { server = true },
  },
}
