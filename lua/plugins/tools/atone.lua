---@type LazySpec
return {
  {
    'XXiaoA/atone.nvim',
    cmd = 'Atone',
    opts = {
      layout = {
        direction = 'right',
        width = 40,
      },
      ui = {
        compact = true,
      },
    },
    keys = {
      { '<leader>u', '<cmd>Atone toggle<cr>', desc = 'Open undotree' },
    },
  },
}
