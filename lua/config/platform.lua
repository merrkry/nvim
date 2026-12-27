---@type 'full' | 'minimal' | 'vscode'
local mode = (vim.g.vscode == 1 or vim.g.vscode == true) and 'vscode' or 'full'

return { os = jit.os, mode = mode }
