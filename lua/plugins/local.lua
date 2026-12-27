---@type LazySpec
return {
	{
		"wrap-guides.nvim",
		dev = true,
		main = "wrap_guides",
		lazy = false,
		opts = {
			widths = function(buf)
				local config = require("lang").by_ft()[vim.bo[buf].filetype]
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
}
