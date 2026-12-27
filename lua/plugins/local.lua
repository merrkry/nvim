---@type LazySpec
return {
	{
		"wrap-guides.nvim",
		dev = true,
		main = "wrap_guides",
		lazy = false,
		opts = {
			widths = function(buf)
				local config = require("lang").by_ft[vim.bo[buf].filetype]
				return config and config.lineWidth or 100
			end,
		},
	},
	{
		"lsp-progress.nvim",
		dev = true,
		main = "lsp_progress",
		enabled = false,
		lazy = false,
		opts = {},
	},
	{
		"ts-install.nvim",
		dev = true,
		main = "ts_install",
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		opts = {
			vscode = not not vim.g.vscode,
			ensure_installed = { "bash", "comment", "diff", "lua", "luadoc", "query", "regex", "vim", "vimdoc" },
			for_filetype = function(ft)
				local entry = require("lang").by_ft[ft]
				return entry and entry.treesitter
			end,
		},
	},
}
