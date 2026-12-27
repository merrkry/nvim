local filters = require('utils.file_filters')

local function open(cwd)
  require('neural-open').open(filters.file_picker_options(cwd or vim.fn.getcwd()))
end

---@type LazySpec
return {
  'dtormoen/neural-open.nvim',
  dependencies = { 'folke/snacks.nvim' },
  lazy = false, -- Track buffer visits before the first search.
  opts = { file_sources = { 'buffers', 'files' } },
  keys = {
    {
      '<leader>f',
      function()
        open(vim.lsp.buf.list_workspace_folders()[1])
      end,
      desc = 'Open file picker at LSP workspace root',
    },
    { '<leader>F', open, desc = 'Open file picker at current working directory' },
  },
}
