-- https://zed.dev/docs/languages/typescript
local inlayHints = {
  parameterNames = { enabled = 'all', suppressWhenArgumentMatchesName = false },
  parameterTypes = { enabled = true },
  variableTypes = { enabled = true, suppressWhenTypeMatchesName = true },
  propertyDeclarationTypes = { enabled = true },
  functionLikeReturnTypes = { enabled = true },
  enumMemberValues = { enabled = true },
}

---@type vim.lsp.Config
return {
  settings = {
    javascript = { inlayHints = inlayHints },
    typescript = { inlayHints = vim.deepcopy(inlayHints) },
  },
}
