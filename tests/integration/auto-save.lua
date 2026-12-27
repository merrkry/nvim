vim.opt.rtp:prepend(vim.fn.stdpath("data") .. "/lazy/auto-save.nvim")
vim.opt.rtp:prepend(".")
require("plugins.tools.auto-save")[1].config()

local function edit(ft)
	local path = vim.fn.tempname()
	vim.cmd.edit(path)
	vim.bo.filetype = ft
	vim.api.nvim_buf_set_lines(0, 0, -1, false, { ft })
	return path
end

vim.o.hidden = true
local commit = edit("gitcommit")
local text = edit("text")
vim.api.nvim_exec_autocmds("FocusLost", {})
assert(vim.fn.readfile(text)[1] == "text")
assert(vim.fn.filereadable(commit) == 0, "Auto-save wrote an excluded commit message")
