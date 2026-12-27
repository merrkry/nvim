vim.g.vscode = true
vim.go.loadplugins = true
dofile("init.lua")

local config = require("lazy.core.config")
assert(config.plugins["mini.nvim"] and config.plugins["nvim-treesitter"])
assert(not config.plugins["nvim-lspconfig"] and not config.plugins["oil.nvim"])
for _, plugin in ipairs(config.to_clean) do
	assert(plugin.name ~= "oil.nvim", "VS Code marked standalone plugins for removal")
end
