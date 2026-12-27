---@type LazySpec
return {
  {
    'FylerOrg/fyler.nvim',
    cmd = 'Fyler',
    init = function()
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('fyler_no_gutter', { clear = true }),
        pattern = 'fyler_finder',
        callback = function(event)
          -- Fyler forces signcolumn=yes after applying win_opts and firing FileType.
          vim.schedule(function()
            for _, win in ipairs(vim.fn.win_findbuf(event.buf)) do
              vim.wo[win].signcolumn = 'no'
              vim.wo[win].statuscolumn = ' '
            end
          end)
        end,
      })
    end,
    opts = {
      use_as_default_explorer = false,
      auto_confirm_simple_mutation = true,
      extensions = {
        git = { enabled = false },
        trash = { enabled = true },
        watcher = { enabled = true },
      },
      integrations = {
        icon = 'mini_icons',
      },
      mappings = {
        n = {
          ["<A-i>"] = {
            action = 'toggle_ui',
            args = { 'hidden_items' },
            desc = 'Toggle hidden files',
          },
        },
      },
      ui = {
        indent_guides = true,
      },
    },
    keys = {
      {
        '<leader>e',
        '<cmd>Fyler kind=split_right_most<CR>',
        desc = 'Open file explorer',
      },
    },
  },
}
