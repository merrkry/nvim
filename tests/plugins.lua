local root = vim.fn.tempname()
local config = root .. '/config/test'
local plugins = root .. '/data/test/lazy/'
local lockfile = config .. '/lazy-lock.json'
---@type table<string, string>
local env = {
  NVIM_APPNAME = 'test',
  XDG_CONFIG_HOME = root .. '/config',
  XDG_DATA_HOME = root .. '/data',
  XDG_CACHE_HOME = root .. '/cache',
  XDG_STATE_HOME = root .. '/state',
  GIT_TERMINAL_PROMPT = '0',
}

local function exec(args, expected_error, cwd)
  local result = vim.system(args, { env = env, cwd = cwd, text = true }):wait(60000)
  local output = result.stdout .. result.stderr
  assert(result.code ~= 124, 'Timed out: ' .. vim.inspect(args))
  if expected_error then
    assert(
      result.code ~= 0 and output:find(expected_error, 1, true), vim.inspect(args) .. '\n' .. output
    )
  else
    assert(result.code == 0, vim.inspect(args) .. '\n' .. output)
  end
  return vim.trim(output)
end

local function write(file, text)
  vim.fn.mkdir(vim.fs.dirname(file), 'p')
  assert(vim.fn.writefile(vim.split(text, '\n'), file) == 0)
end

local function manage(action, name, expected_error)
  return exec({ vim.v.progpath, '-l', 'scripts/plugins.lua', action, name }, expected_error)
end

local function lock()
  return vim.json.decode(table.concat(vim.fn.readfile(lockfile), '\n'))
end

local files = {
  'lua/config/bootstrap.lua', 'lua/config/platform.lua', 'lua/config/options.lua',
  'lua/config/keymaps.lua', 'lua/config/autocmds.lua', 'lua/config/save.lua',
  'lua/plugins/manager.lua', 'lazy-lock.json',
}
for _, file in ipairs(files) do
  vim.fn.mkdir(vim.fs.dirname(config .. '/' .. file), 'p')
  assert(vim.uv.fs_copyfile(file, config .. '/' .. file))
end
write(
  config .. '/init.lua',
  [[
vim.g.mapleader = ' '
require('config.options')
require('config.keymaps')
require('config.autocmds')
local opts = require('config.bootstrap')
require('lazy').setup(opts)
]]
)

local cache = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
local revision = lock()['lazy.nvim'].commit
local manager = root .. '/manager.git'
exec({ 'git', 'clone', '--bare', cache, manager })
exec({ 'git', '-C', manager, 'branch', '-f', 'main', revision })
env.GIT_CONFIG_COUNT = '1'
env.GIT_CONFIG_KEY_0 = 'url.' .. manager .. '.insteadOf'
env.GIT_CONFIG_VALUE_0 = 'https://github.com/folke/lazy.nvim.git'
assert(manage('list'):find('lazy.nvim', 1, true))
manage('restore', 'lazy.nvim')
assert(exec({ 'git', '-C', plugins .. 'lazy.nvim', 'rev-parse', 'HEAD' }) == revision)

for _, vscode in ipairs({ 0, 1 }) do
  local output = exec({
    vim.v.progpath,
    '--headless',
    '-i',
    'NONE',
    '--cmd',
    'let g:vscode = ' .. vscode,
    '+luafile tests/integration/editor.lua',
    '+qa!',
  })
  assert(output == 'ok', output)
end

local origin = root .. '/upstream'
local function git(dir, ...)
  return exec({ 'git', '-C', dir, ... })
end
local function commit(text)
  write(origin .. '/version', text)
  git(origin, 'add', 'version', '.gitignore')
  git(
    origin, '-c', 'user.name=Test', '-c', 'user.email=test@example.org', '-c',
    'commit.gpgsign=false', 'commit', '-m', text
  )
  return git(origin, 'rev-parse', 'HEAD')
end
exec({ 'git', 'init', '-b', 'main', origin })
write(origin .. '/.gitignore', '/built')
local first = commit('first')
env.ORIGIN = origin
exec({ 'git', 'clone', origin, origin .. '-two' })
write(
  config .. '/lua/plugins/example.lua',
  [[
return {
  {
    name = 'one',
    url = vim.env.ORIGIN,
    build = function(plugin)
      assert(not vim.env.FAIL_BUILD, 'build failed')
      vim.fn.writefile({ 'built' }, plugin.dir .. '/built', 'a')
    end,
  },
  { name = 'two', url = vim.env.ORIGIN .. '-two', lazy = true },
}
]]
)
manage('install', 'one')
assert(lock().one.commit == first and not lock().two)
assert(not vim.uv.fs_stat(plugins .. 'two'))
manage('build', 'one')
assert(#vim.fn.readfile(plugins .. 'one/built') == 2)
manage('install', 'two')
manage('build', 'two', 'No build hook')
local second = commit('second')
git(plugins .. 'two', 'fetch', origin, 'main')
git(plugins .. 'two', 'checkout', second)
manage('update', 'one')
assert(lock().one.commit == second and lock().two.commit == first)
assert(git(plugins .. 'two', 'rev-parse', 'HEAD') == second)
git(plugins .. 'one', 'checkout', first)
manage('restore', 'one')
assert(git(plugins .. 'one', 'rev-parse', 'HEAD') == second)
git(plugins .. 'one', 'checkout', first)
manage('lock', 'one')
assert(lock().one.commit == first)
manage('reinstall', 'one')
assert(#vim.fn.readfile(plugins .. 'one/built') == 1)
assert(git(plugins .. 'one', 'rev-parse', 'HEAD') == first)
local saved = vim.fn.readfile(lockfile)
env.FAIL_BUILD = '1'
manage('build', 'one', 'build failed')
manage('reinstall', 'one', 'install failed')
env.FAIL_BUILD = nil
assert(#vim.fn.readfile(plugins .. 'one/built') == 1)
manage('update', 'unknown', 'Unknown plugin')
manage('reinstall', 'lazy.nvim', 'Cannot reinstall')
write(plugins .. 'one/version', 'uncommitted')
manage('reinstall', 'one', 'Check local changes')
assert(vim.fn.readfile(plugins .. 'one/version')[1] == 'uncommitted')
git(plugins .. 'one', 'restore', 'version')
write(plugins .. 'one/notes', 'untracked')
manage('reinstall', 'one', 'Check local changes')
assert(vim.fn.readfile(plugins .. 'one/notes')[1] == 'untracked')
assert(vim.deep_equal(saved, vim.fn.readfile(lockfile)))
env.FAIL_BUILD = '1'
manage('update', 'one', 'update failed')
env.FAIL_BUILD = nil
assert(vim.deep_equal(saved, vim.fn.readfile(lockfile)))
assert(git(plugins .. 'one', 'rev-parse', 'HEAD') == second)
assert(vim.fn.delete(plugins .. 'two', 'rf') == 0)
manage('restore')
assert(git(plugins .. 'one', 'rev-parse', 'HEAD') == first)
assert(git(plugins .. 'two', 'rev-parse', 'HEAD') == first)
assert(vim.deep_equal(saved, vim.fn.readfile(lockfile)))
manage('update')
assert(lock().one.commit == second and lock().two.commit == first)
git(plugins .. 'one', 'checkout', first)
manage('lock')
assert(lock().one.commit == first and lock().two.commit == first)

write(
  config .. '/lua/plugins/local.lua',
  [[
return {
  {
    'early.nvim',
    dev = true,
    lazy = false,
    opts = {},
    init = function()
      vim.fn.writefile({ 'init' }, vim.env.ORIGIN .. '/started')
    end,
  },
  { 'wrap-guides.nvim', dev = true, main = 'wrap_guides', cmd = 'WrapGuides', opts = {} },
}
]]
)
write(
  config .. '/local/early.nvim/lua/early.lua',
  [[
return {
  setup = function()
    vim.api.nvim_create_autocmd('FileType', {
      pattern = 'lua',
      callback = function() vim.g.early = true end,
    })
  end,
}
]]
)
write(
  config .. '/local/wrap-guides.nvim/lua/wrap_guides.lua',
  [[
return {
  setup = function()
    vim.api.nvim_create_user_command('WrapGuides', function() vim.g.guides = true end, {})
  end,
}
]]
)
write(
  root .. '/verify.lua',
  [[
assert(vim.g.early and not package.loaded.wrap_guides)
vim.cmd.WrapGuides()
assert(vim.g.guides)
print('loaded')
]]
)
manage('reinstall', 'early.nvim', 'Local plugins')
assert(not vim.uv.fs_stat(origin .. '/started'))
local output = exec({
  vim.v.progpath,
  '--headless',
  '-i',
  'NONE',
  '+luafile ' .. root .. '/verify.lua',
  '+qa!',
  config .. '/init.lua',
})
assert(output == 'loaded', output)
assert(vim.uv.fs_stat(origin .. '/started'))
print('Plugin checks passed')
