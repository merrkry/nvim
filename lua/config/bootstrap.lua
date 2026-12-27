local path = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(path) then
  local result = vim.system({
    'git',
    'clone',
    '--filter=blob:none',
    '--branch=stable',
    'https://github.com/folke/lazy.nvim.git',
    path,
  }, { env = { GIT_TERMINAL_PROMPT = '0' } }):wait()
  assert(result.code == 0, 'Failed to clone lazy.nvim: ' .. result.stderr)
end
vim.opt.rtp:prepend(path)

-- Use cond so reduced profiles never clean standalone plugins from the shared installation.
local mode = require('config.platform').mode
local function enabled(plugin)
  if mode == 'full' then
    return true
  end
  if mode == 'minimal' and (plugin.name == 'onedark.nvim' or plugin.name == 'better-escape.nvim') then
    return true
  end
  return vim.list_contains({
    'lazy.nvim',
    'mini.nvim',
    'hop.nvim',
    'im-switch.nvim',
    'plenary.nvim',
    'nvim-surround',
    'nvim-treesitter',
    'ts-install.nvim',
    'nvim-treesitter-textobjects',
    'nvim-tree-pairs',
  }, plugin.name)
end

-- lazy.nvim rebuilds runtimepath from existing directories before parsers are installed.
vim.fn.mkdir(vim.fn.stdpath('data') .. '/site', 'p')
local opts = {
  local_spec = false,
  spec = { { import = 'plugins' } },
  defaults = { cond = enabled },
  dev = { path = vim.fn.stdpath('config') .. '/local' },
  rocks = { enabled = false },
  change_detection = { enabled = false },
}
return opts --[[@as LazyConfig]]
