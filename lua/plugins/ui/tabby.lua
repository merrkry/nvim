---@type LazySpec
return {
  'nanozuki/tabby.nvim',
  version = '2.*',
  opts = {
    line = function(line)
      return {
        line.tabs().foreach(function(tab)
          return {
            ' ',
            tab.number(),
            ' ',
            tab.name(),
            ' ',
            hl = tab.is_current() and 'TabLineSel' or 'TabLine',
          }
        end),
        { { ' ', hl = 'TabLineSel' } },
        hl = 'TabLineFill',
      }
    end,
  },
}
