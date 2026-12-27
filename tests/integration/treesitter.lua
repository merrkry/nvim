local data = vim.fn.stdpath('data')
local ts_path = data .. '/lazy/nvim-treesitter'
vim.opt.rtp:remove(data .. '/site')
vim.env.XDG_DATA_HOME = vim.fn.tempname()
local site = vim.fn.stdpath('data') .. '/site'
vim.opt.rtp:prepend(site)
vim.opt.rtp:prepend('local/ts-install.nvim')
vim.opt.rtp:prepend(ts_path)

local api = vim.api
local ts = vim.treesitter
local installer = require('ts_install')
local backend = require('nvim-treesitter')
local parser = site .. '/parser/lua.so'
local bundled = assert(api.nvim_get_runtime_file('parser/lua.*', false)[1])

-- Keep the real parser, queries and FileType events. Control only the download
-- boundary so a second buffer can arrive while a batch is still in flight.
local calls = {}
---@type fun(err: any, ok: boolean)?
local finish
backend.install = function(languages, opts)
  table.insert(calls, { languages = languages, force = opts.force })
  return {
    await = function(_, callback)
      finish = callback
    end,
  }
end

local function link_queries(lang)
  local source = ts_path .. '/runtime/queries/' .. lang
  assert(vim.uv.fs_symlink(source, site .. '/queries/' .. lang, { dir = true }))
end

local function complete(success)
  assert(vim.wait(1000, function()
      return finish ~= nil
    end))
  local callback = assert(finish)
  finish = nil
  callback(nil, success)
end

local function buffer(ft)
  local buf = api.nvim_create_buf(true, false)
  vim.bo[buf].filetype = ft
  return buf
end

local function highlighted(buf)
  return ts.highlighter.active[buf] ~= nil
end

local function indented(buf)
  return tostring(vim.bo[buf].indentexpr):find('nvim-treesitter', 1, true) ~= nil
end

local opts = {
  ensure_installed = { 'lua' },
  vscode = false,
  for_filetype = function(ft)
    if ft == 'csv' then
      return false
    end
  end,
}
vim.fn.mkdir(site .. '/parser', 'p')
vim.fn.mkdir(site .. '/queries', 'p')
assert(vim.uv.fs_copyfile(bundled, parser))
assert(not ts.query.get('lua', 'indents'))
installer.setup(opts)
local task = assert(installer.install({ 'lua' }))
local first = buffer('lua')
api.nvim_set_current_buf(first)
vim.cmd.split()
assert(vim.wait(1000, function()
    return finish ~= nil
  end))
local second = buffer('lua')
-- A new request during the download must run next, even for a query-only language.
assert(installer.install({ 'html_tags' }) == task)
local closed = buffer('lua')
api.nvim_buf_delete(closed, { force = true })
local changed = buffer('lua')
vim.bo[changed].filetype = 'csv'
buffer('not_a_language')
assert(#calls == 1 and calls[1].force and vim.deep_equal(calls[1].languages, { 'lua' }))
link_queries('lua')
complete(true)
assert(vim.wait(1000, function()
    return finish ~= nil
  end))
assert(vim.deep_equal(calls[2].languages, { 'html_tags' }))
link_queries('html_tags')
complete(true)
assert(task:wait(1000))
assert(highlighted(first) and highlighted(second))
assert(not highlighted(changed))
assert(indented(first))
for _, win in ipairs(vim.fn.win_findbuf(first)) do
  assert(vim.wo[win].foldmethod == 'expr')
end
vim.cmd.buffer(second)
assert(vim.wo.foldmethod == 'expr')
vim.bo[second].filetype = 'csv'
assert(not highlighted(second) and api.nvim_get_option_value('foldmethod', { win = 0 }) == 'manual')
assert(not installer.install({ 'lua', 'html_tags', 'not_a_language' }))
assert(#calls == 2)

-- An unsuccessful install must not poison future requests.
assert(vim.uv.fs_unlink(parser))
local notify = vim.notify
local messages = {}
vim.notify = function(message)
  table.insert(messages, message)
end
local failed = assert(installer.install({ 'lua' }))
complete(false)
assert(not failed:wait(1000))
vim.notify = notify
assert(#messages == 1 and messages[1]:find('lua', 1, true))
local retry = assert(installer.install({ 'lua' }))
assert(vim.wait(1000, function()
    return finish ~= nil
  end))
assert(vim.uv.fs_copyfile(bundled, parser))
complete(true)
assert(retry:wait(1000))
assert(#calls == 4)

-- A language with folds but no indent queries must keep the filetype's indent expression.
local diff = assert(api.nvim_get_runtime_file('parser/diff.*', false)[1])
assert(vim.uv.fs_copyfile(diff, site .. '/parser/diff.so'))
link_queries('diff')
local patch = api.nvim_create_buf(true, false)
vim.bo[patch].indentexpr = '42'
vim.bo[patch].filetype = 'diff'
assert(highlighted(patch) and vim.bo[patch].indentexpr == '42')
vim.cmd.buffer(patch)
assert(api.nvim_get_option_value('foldmethod', { win = 0 }) == 'expr')

opts.vscode = true
installer.setup(opts)
local embedded = buffer('lua')
ts.start(embedded, 'lua')
assert(vim.wait(1000, function()
    return not highlighted(embedded)
  end))
assert(not indented(embedded))
assert(ts.get_parser(embedded, 'lua'))
print('Tree-sitter checks passed')
