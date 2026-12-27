---@type LazySpec
return {
  'navarasu/onedark.nvim',
  cond = require('config.platform').mode ~= 'vscode',
  lazy = false,
  priority = 1000,
  config = function()
    vim.o.background = 'dark'
    require('onedark').setup({
      style = 'warm',
      transparent = true,
      code_style = { comments = 'none' },
      highlights = {
        NormalFloat = { bg = 'none' },
        FloatBorder = { bg = 'none' },
        Pmenu = { bg = 'none' },
        TabLine = { link = 'Normal' },
        TabLineFill = { link = 'Normal' },
        TabLineSel = { fg = '$fg', bg = '$bg_d' },

        -- https://github.com/zed-industries/zed/blob/main/assets/themes/one/one.json
        DiagnosticError = { fg = '#d07277' },
        DiagnosticWarn = { fg = '#dec184' },
        DiagnosticInfo = { fg = '#74ade8' },
        DiagnosticHint = { fg = '#788ca6' },

        -- Highlight `{}` and `{var}` in Rust format strings.
        ['@lsp.type.formatSpecifier.rust'] = { link = '@punctuation.bracket' },
        ['@lsp.type.variable.rust'] = { link = '@variable' },

        TreesitterContextBottom = { fmt = 'underline', sp = '$grey' },
        BlinkPairsOrange = { fg = '$orange' },
        BlinkPairsPurple = { fg = '$purple' },
        BlinkPairsBlue = { fg = '$blue' },
        BlinkPairsUnmatched = { fg = '$red' },
        BlinkCmpMenuSelection = { link = 'Visual' },
        RenderMarkdownH1Bg = { link = 'ColorColumn' },
      },
    })
    vim.cmd.colorscheme('onedark')
  end,
}
