assert(vim.env.NVIM_APPNAME == 'nvim-check')
local config = vim.fn.tempname()
vim.fn.mkdir(config, 'p')
assert(vim.uv.fs_symlink(vim.fn.getcwd(), config .. '/nvim-check', { dir = true }))
vim.env.XDG_CONFIG_HOME = config

local function run(args)
  local result = vim.system(args, { text = true }):wait()
  io.stdout:write(result.stdout or '')
  io.stderr:write(result.stderr or '')
  assert(result.code == 0, table.concat(args, ' ') .. ' failed')
end

local nvim = vim.v.progpath
run({ nvim, '-l', 'scripts/plugins.lua', 'restore' })
local emmy = vim.json.decode(table.concat(vim.fn.readfile('.emmyrc.json'), '\n'))
local root = vim.fn.stdpath('data') .. '/lazy/'
local lock = vim.json.decode(table.concat(vim.fn.readfile('lazy-lock.json'), '\n'))
for name in vim.spairs(lock) do
  local path = root .. name .. '/lua'
  if vim.fn.isdirectory(path) == 1 then
    table.insert(emmy.workspace.library, {
      path = path,
      ignoreGlobs = { '**/minit.lua', '**/plenary/busted.lua', '**/plenary/_meta/**' },
    })
  end
end
local file = config .. '/check.json'
assert(vim.fn.writefile({ vim.json.encode(emmy) }, file) == 0)
run({ 'emmylua_check', '--warnings-as-errors', '-c', file, '.' })

local tests = vim.fn.glob('tests/*.lua', false, true)
vim.list_extend(tests, vim.fn.glob('local/*/tests/*.lua', false, true))
vim.list_extend(tests, { 'tests/integration/auto-save.lua', 'tests/integration/treesitter.lua' })
for _, test in ipairs(tests) do
  if test ~= 'tests/run.lua' then
    run({ nvim, '-u', 'NONE', '-l', test })
  end
end
