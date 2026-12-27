local M = {}

local excluded = {
  '.direnv', '.git', '.gradle', '.next', '.nuxt', '.svelte-kit', '.venv', '.zig-cache',
  '__pycache__', 'node_modules', 'result', 'target', 'venv', 'zig-out', 'cmake-build-*', 'result-*',
  '*.lock', '*-lock.json', '*-lock.yaml', '*.lock.json', 'bun.lockb', 'go.sum',
  'npm-shrinkwrap.json',
}

-- Open buffers bypass the file finder, so also match their path components.
local matchers = vim.tbl_map(vim.glob.to_lpeg, excluded)
local function include_file(item)
  if not item.file then
    return true
  end
  for component in item.file:gmatch('[^/\\]+') do
    for _, matcher in ipairs(matchers) do
      if matcher:match(component) then
        return false
      end
    end
  end
  return true
end

function M.grep_options()
  return { exclude = vim.list_slice(excluded), hidden = true, ignored = false }
end

---@param cwd? string
function M.file_picker_options(cwd)
  return vim.tbl_extend(
    'force', M.grep_options(), { cwd = cwd, filter = { filter = include_file } }
  )
end

return M
