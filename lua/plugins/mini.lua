---@type LazySpec
return {
  'nvim-mini/mini.nvim',
  priority = 900,
  config = function()
    local ai = require('mini.ai')
    ---@param name string
    ---@return function
    local function gen_ts_ai_pair(name)
      return ai.gen_spec.treesitter({
        a = '@' .. name .. '.outer',
        i = '@' .. name .. '.inner',
      })
    end

    ai.setup({
      custom_textobjects = {
        a = gen_ts_ai_pair('parameter'),
        -- b: builtin ( [ {
        B = gen_ts_ai_pair('block'),
        c = gen_ts_ai_pair('class'),
        C = gen_ts_ai_pair('comment'),
        f = gen_ts_ai_pair('function'),
        F = gen_ts_ai_pair('call'),
        i = gen_ts_ai_pair('conditional'),
        I = gen_ts_ai_pair('loop'),
        -- p: builtin paragraph
				-- q: builtin " ' `
        r = gen_ts_ai_pair('return'),
        s = gen_ts_ai_pair('statement'),
        -- t: builtin tag
      },
      search_method = 'cover',
    })
    require('mini.splitjoin').setup()
    if vim.g.vscode then
      return
    end

    require('mini.basics').setup({ mappings = { windows = true, move_with_alt = true } })
    local icons = require('mini.icons')
    icons.setup()
    icons.mock_nvim_web_devicons()
    require('mini.bracketed').setup()
    require('mini.cursorword').setup({ delay = vim.o.updatetime })
    local patterns = require('mini.hipatterns')
    patterns.setup({ highlighters = { hex_color = patterns.gen_highlighter.hex_color() } })
    require('mini.move').setup()
    require('mini.trailspace').setup({ only_in_normal_buffers = true })
  end,
}
