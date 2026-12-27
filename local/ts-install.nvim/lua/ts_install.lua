local async = vim.async
local api = vim.api
local ts = vim.treesitter
local backend = require('nvim-treesitter')
local parsers = require('nvim-treesitter.parsers')
local site = vim.fn.stdpath('data') .. '/site'
local indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
local foldexpr = 'v:lua.vim.treesitter.foldexpr()'
local vscode = false
local M = {}

-- Some dependencies (e.g. ecma) supply only queries. For ordinary languages
-- the upstream installer accepts either artifact, so repair incomplete pairs.
local function ready(lang)
  local spec = parsers[lang]
  if not vim.uv.fs_stat(site .. '/queries/' .. lang) then
    return false
  end
  if spec.install_info and not vim.uv.fs_stat(site .. '/parser/' .. lang .. '.so') then
    return false
  end
  for _, dep in ipairs(spec.requires or {}) do
    if not ready(dep) then
      return false
    end
  end
  return true
end

local function fold(buf, enable)
  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    local opts = vim.wo[win][0]
    if enable then
      opts.foldexpr = foldexpr
      opts.foldmethod = 'expr'
    elseif opts.foldmethod == 'expr' and (opts.foldexpr == foldexpr or opts.foldexpr == '0') then
      opts.foldmethod = vim.go.foldmethod
      opts.foldexpr = vim.go.foldexpr
    end
  end
end

local function attach(buf, lang)
  if not api.nvim_buf_is_loaded(buf) or ts.language.get_lang(vim.bo[buf].filetype) ~= lang then
    return
  end
  if not ts.language.add(lang) then
    return
  end
  if vscode then
    ts.get_parser(buf, lang)
    return
  end
  ts.start(buf, lang)
  vim.b[buf].ts_install_active = true
  if ts.query.get(lang, 'indents') then
    vim.bo[buf].indentexpr = indentexpr
  end
  if ts.query.get(lang, 'folds') then
    vim.b[buf].ts_folds = true
    fold(buf, true)
  end
end

local function detach(buf)
  if not vim.b[buf].ts_install_active then
    return
  end
  ts.stop(buf)
  if vim.bo[buf].indentexpr == indentexpr then
    vim.bo[buf].indentexpr = ''
  end
  if vim.b[buf].ts_folds then
    fold(buf, false)
    vim.b[buf].ts_folds = nil
  end
  vim.b[buf].ts_install_active = nil
end

---@type table<string, table<integer, boolean>>
local pending = {}
local worker

-- Keep requests in the table until their batch finishes. Other FileType
-- events can join an active install or queue a new language for the next batch.
---@async
local function drain()
  async.await(vim.schedule)
  local success = true
  while next(pending) do
    local batch = vim.tbl_keys(pending)
    local missing = vim.tbl_filter(function(lang)
      return not ready(lang)
    end, batch)
    if #missing > 0 then
      local err, ok = async.await(function(done)
        backend.install(missing, { force = true, max_jobs = 4 }):await(done)
      end)
      if err then
        error(err)
      end
      success = success and ok == true
      -- Refresh Neovim's runtime and query caches after creating files under site.
      vim.o.runtimepath = vim.o.runtimepath
    end
    for _, lang in ipairs(batch) do
      local buffers = pending[lang]
      pending[lang] = nil
      if ready(lang) then
        for buf in pairs(buffers) do
          local attached, message = pcall(attach, buf, lang)
          if not attached then
            vim.notify(tostring(message), vim.log.levels.ERROR)
          end
        end
      else
        success = false
        vim.notify(
          'Tree-sitter installation failed for ' .. lang .. '. See :TSLog', vim.log.levels.ERROR
        )
      end
    end
  end
  return success
end

---@param lang string
---@param buf? integer
local function request(lang, buf)
  if not parsers[lang] or parsers[lang].tier == 4 then
    return
  end
  if not pending[lang] and ready(lang) then
    if buf then
      attach(buf, lang)
    end
    return
  end
  pending[lang] = pending[lang] or {}
  if buf then
    pending[lang][buf] = true
  end
  if not worker then
    worker = async.run(drain):detach()
    worker:on_complete(function(err)
      worker = nil
      if err then
        pending = {}
        vim.notify(tostring(err), vim.log.levels.ERROR)
      end
    end)
  end
end

---@param languages string[]
---@return vim.async.Task<boolean>?
function M.install(languages)
  for _, lang in ipairs(languages) do
    request(lang)
  end
  return worker
end

---@class TsInstallOptions
---@field vscode           boolean
---@field ensure_installed string[]
---@field for_filetype     fun(ft: string): false | string[] | nil

---@param opts TsInstallOptions
function M.setup(opts)
  vscode = opts.vscode
  local group = api.nvim_create_augroup('TsInstall', {})
  api.nvim_create_autocmd('FileType', {
    group = group,
    callback = function(event)
      local buf = event.buf
      detach(buf)
      if vscode then
        -- Built-in ftplugins can start their own highlighters.
        vim.schedule(function()
          if api.nvim_buf_is_loaded(buf) then
            ts.stop(buf)
          end
        end)
      end
      local extra = opts.for_filetype(event.match)
      local lang = ts.language.get_lang(event.match)
      if not lang or extra == false then
        return
      end
      request(lang, buf)
      if extra then
        M.install(extra)
      end
    end,
  })
  if not vscode then
    api.nvim_create_autocmd('BufWinEnter', {
      group = group,
      callback = function(event)
        if vim.b[event.buf].ts_folds then
          fold(event.buf, true)
        end
      end,
    })
  end
  M.install(opts.ensure_installed)
end

return M
