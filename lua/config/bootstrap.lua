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

-- Both profiles share the lockfile and plugin root. Keep standalone specs
-- visible to lazy.nvim so a sync from VS Code cannot remove them.
local function enabled(plugin)
  return not vim.g.vscode
    or vim.list_contains({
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
