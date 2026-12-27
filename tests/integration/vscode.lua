-- Exercise a first launch with plugins present but no parser directory yet.
local installed = vim.fn.stdpath('data')
vim.env.XDG_DATA_HOME = vim.fn.tempname()
local data = vim.fn.stdpath('data')
vim.fn.mkdir(data, 'p')
assert(vim.uv.fs_symlink(installed .. '/lazy', data .. '/lazy', { dir = true }))

vim.g.vscode = true
vim.go.loadplugins = true
dofile('init.lua')

local config = require('lazy.core.config')
assert(config.plugins["mini.nvim"]._.loaded and config.plugins["ts-install.nvim"]._.loaded)
assert(vim.list_contains(vim.api.nvim_list_runtime_paths(), data .. '/site'))
-- Reuse the standalone install before the scheduled batch starts.
for _, dir in ipairs({ 'queries', 'parser' }) do
  assert(vim.uv.fs_symlink(installed .. '/site/' .. dir, data .. '/site/' .. dir, { dir = true }))
end
assert(not config.plugins["nvim-lspconfig"] and not config.plugins["oil.nvim"])
local locked = vim.json.decode(table.concat(vim.fn.readfile(config.options.lockfile), '\n'))
for _, plugin in ipairs(config.to_clean) do
  assert(not locked[plugin.name], 'VS Code marked a locked plugin for removal: ' .. plugin.name)
end
