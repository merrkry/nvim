vim.go.loadplugins = true
dofile("init.lua")
local install = require("ts_install").install({})
if install then
	assert(install:wait(180000), "Failed to install base parsers")
end

assert(vim.lsp.is_enabled("typos_lsp") and vim.lsp.is_enabled("emmylua_ls"))
assert(not vim.lsp.is_enabled("rust_analyzer"), "rustaceanvim owns Rust")
assert(vim.lsp.config.emmylua_ls.capabilities.textDocument.completion.completionItem.snippetSupport)
assert(vim.lsp.config.nixd.settings.nixd.formatting.command[1] == "nixfmt")
assert(vim.fn.maparg("gO", "n") ~= "", "LSP setup removed the insert-line mapping")
assert(vim.fn.maparg("<C-S>", "i", false, true).desc:find("Save"))
assert(vim.deep_equal(require("lint").linters_by_ft["yaml.ghaction"], { "actionlint" }))
assert(vim.deep_equal(require("conform").formatters_by_ft.cpp, { "clang-format" }))
