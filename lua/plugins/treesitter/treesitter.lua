---@type LazySpec
return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		build = function()
			assert(require("nvim-treesitter").update():wait(300000), "Tree-sitter update failed")
		end,
		config = function()
			local utils = require("utils.treesitter")

			utils.setup()

			utils.install_parsers({
				"bash",
				"comment",
				"diff",
				"lua",
				"luadoc",
				"query",
				"regex",
				"vim",
				"vimdoc",
			})
		end,
	},
}
