-- nvim -l skips init.lua. Load the same specs, without starting the editor's plugins.
local action, name = arg[1], arg[2]
local actions = { 'list', 'install', 'reinstall', 'build', 'update', 'restore', 'lock' }
assert(
  #arg <= 2 and vim.list_contains(actions, action),
  'Usage: plugins {' .. table.concat(actions, '|') .. '} [name]'
)
if action == 'build' or action == 'reinstall' then
  assert(name, action .. ' requires a plugin name')
end

vim.env.GIT_TERMINAL_PROMPT = '0'
local opts = require('config.bootstrap')
local lazy = require('lazy')
local config = require('lazy.core.config')
local lock = require('lazy.manage.lock')
local git = require('lazy.manage.git')
local path = vim.fn.stdpath('config') .. '/lazy-lock.json'

-- Lazy rewrites its entire lock even during install and restore. Let it write
-- to a temporary file and publish only the requested changes after success.
opts.lockfile = vim.fn.tempname()
local original = {}
if vim.uv.fs_stat(path) then
  assert(vim.uv.fs_copyfile(path, opts.lockfile))
  original = vim.json.decode(table.concat(vim.fn.readfile(opts.lockfile), '\n'))
  for key, entry in pairs(original) do
    assert(
      type(key) == 'string' and type(entry.branch) == 'string' and type(entry.commit) == 'string',
      'Invalid lock entry: ' .. key
    )
  end
end
opts.install = { missing = false }
opts.headless = { colors = false, task = false, process = false }
opts.concurrency = 6
vim.go.loadplugins = true
vim.api.nvim_create_autocmd('User', {
  pattern = 'LazyPlugins',
  callback = function()
    for _, plugin in pairs(config.plugins) do
      plugin.lazy = true
      -- A nil field inherits from the spec. Suppress editor hooks even on VeryLazy
      -- and when a build requires a plugin's Lua module.
      for _, field in ipairs({ 'init', 'config', 'opts', 'event', 'keys', 'ft', 'cmd' }) do
        rawset(plugin, field, false)
      end
    end
  end,
})
lazy.setup(opts)
for _, notice in ipairs(config.spec.notifs) do
  if notice.level >= vim.log.levels.ERROR then
    error(notice.msg)
  end
end
if name and not config.plugins[name] then
  error('Unknown plugin: ' .. name)
end

local names = name and { name } or vim.fn.sort(vim.tbl_keys(config.plugins))
if action == 'list' then
  for _, key in ipairs(names) do
    local state = config.plugins[key]._
    local status = not state.installed and 'missing' or state.is_local and 'local' or 'installed'
    io.stdout:write(key, '\t', status, '\n')
  end
  return
end

local function run(command, targets, locked)
  if #targets == 0 then
    return
  end
  lazy[command]({ plugins = targets, wait = true, show = false, lockfile = locked })
  for _, key in ipairs(targets) do
    local plugin = config.plugins[key]
    assert(not require('lazy.core.plugin').has_errors(plugin), command .. ' failed: ' .. key)
    assert(plugin._.installed, 'Not installed: ' .. key)
  end
end

if action == 'build' then
  ---@type LazyPlugin
  local plugin = config.plugins[name]
  assert(plugin._.installed, 'Not installed: ' .. name)
  local file = vim.uv.fs_stat(plugin.dir .. '/build.lua')
    or vim.uv.fs_stat(plugin.dir .. '/build/init.lua')
  assert(plugin.build or (plugin.build == nil and file), 'No build hook: ' .. name)
  run('build', names)
  return
end

local installed, missing = {}, {}
for _, key in ipairs(names) do
  local plugin = config.plugins[key]
  if plugin._.is_local then
    assert(not name, 'Local plugins are managed by the checkout: ' .. key)
  else
    if action == 'restore' then
      assert(original[key], 'No locked revision: ' .. key)
    end
    if not plugin._.installed then
      table.insert(missing, key)
    elseif action ~= 'restore' or assert(git.info(plugin.dir)).commit ~= original[key].commit then
      table.insert(installed, key)
    end
  end
end

-- Keep the previous checkout until the replacement (including its build) succeeds.
local function reinstall(plugin)
  assert(plugin.name ~= 'lazy.nvim', 'Cannot reinstall the running plugin manager')
  local dir = plugin.dir
  assert(dir == config.options.root .. '/' .. plugin.name and not plugin.name:find('[/\\]'))
  local stat = assert(vim.uv.fs_lstat(dir))
  assert(stat.type == 'directory', 'Refusing to replace a symlink: ' .. dir)
  assert(vim.uv.fs_stat(dir .. '/.git'), 'Not a Git checkout: ' .. dir)
  local status = vim.system({ 'git', 'status', '--porcelain' }, {
    cwd = dir,
  }):wait()
  assert(status.code == 0 and status.stdout == '', 'Check local changes in ' .. dir)
  local backup = vim.fn.stdpath('data') .. '/reinstall-' .. plugin.name
  assert(not vim.uv.fs_lstat(backup), 'Previous backup exists: ' .. backup)
  assert(vim.uv.fs_rename(dir, backup))
  plugin._.installed = false
  local ok, err = pcall(run, 'install', names, true)
  if not ok then
    if vim.uv.fs_lstat(dir) then
      assert(vim.fn.delete(dir, 'rf') == 0, 'Previous checkout saved in ' .. backup)
    end
    vim.fn.delete(dir .. '.cloning')
    assert(vim.uv.fs_rename(backup, dir))
    error(err)
  end
  assert(vim.fn.delete(backup, 'rf') == 0, 'Could not remove ' .. backup)
end

if action == 'lock' then
  assert(#missing == 0, 'Not installed: ' .. table.concat(missing, ', '))
  lock.update()
elseif action == 'reinstall' and #installed > 0 then
  reinstall(config.plugins[name])
else
  if action == 'install' and #missing == 0 then
    return
  end
  run('install', missing, action ~= 'update')
  if action == 'restore' then
    -- Installing missing plugins also records the current HEAD of every installed one.
    lock.lock = vim.deepcopy(original)
    run('restore', installed, true)
  elseif action == 'update' then
    run('update', installed)
  end
end

if action == 'restore' then
  for _, key in ipairs(names) do
    if not config.plugins[key]._.is_local then
      assert(
        assert(git.info(config.plugins[key].dir)).commit == original[key].commit,
        'Revision mismatch: ' .. key
      )
    end
  end
  return
end

local result = lock.lock
if name or action == 'install' then
  for _, key in ipairs(name and names or missing) do
    original[key] = assert(result[key])
  end
  result = original
end
local rows = {}
for _, key in ipairs(vim.fn.sort(vim.tbl_keys(result))) do
  local entry = result[key]
  rows[#rows + 1] = ('  %s: { "branch": %s, "commit": %s }'):format(
    vim.json.encode(key), vim.json.encode(entry.branch), vim.json.encode(entry.commit)
  )
end
local contents = '{\n' .. table.concat(rows, ',\n') .. '\n}\n'
local temp = path .. '.' .. vim.fn.getpid()
local fd = assert(vim.uv.fs_open(temp, 'wx', 420))
local written = vim.uv.fs_write(fd, contents)
assert(vim.uv.fs_close(fd))
assert(written == #contents, 'Could not write ' .. temp)
assert(vim.uv.fs_rename(temp, path))
