local platform = require('config.platform')
local o = vim.o

-- Neovim caches the provider on first use. Keep the unnamed register separate.
if platform.mode == 'vscode' then
  vim.g.clipboard = vim.g.vscode_clipboard
elseif platform.os == 'Windows' then
  vim.g.clipboard = 'win32yank'
end
o.clipboard = ''

o.showmode = false
o.ignorecase = true
o.smartcase = true
o.infercase = true
o.inccommand = 'split'

if platform.mode == 'vscode' then
  return
end

o.undofile = true
o.swapfile = false
o.writebackup = false
-- Skip unnamed and special windows when writing sessions, including :restart.
o.sessionoptions = 'curdir,folds,tabpages,winsize,winpos,localoptions'
o.updatetime = 1000
o.timeoutlen = 250
o.mouse = 'a'

o.shiftwidth = 4
o.tabstop = 4
o.smartindent = true
o.formatoptions = 'qjl1'
o.completeopt = 'menuone,noselect'
o.virtualedit = 'block'

o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = 'yes'
o.scrolloff = 8
o.wrap = true
o.breakindent = true
o.linebreak = true
o.foldlevel = 99
o.foldlevelstart = 99

o.splitbelow = true
o.splitright = true
o.splitkeep = 'screen'
o.winborder = 'rounded'
o.fillchars = 'eob: ,horiz:─,horizdown:┬,horizup:┴,msgsep:─,vert:│,verthoriz:┼,vertleft:┤,vertright:├'
o.laststatus = 3
o.showtabline = 2
o.ruler = false
vim.opt.shortmess:append('WcC')

if #vim.api.nvim_list_uis() > 0 then
  require('vim._core.ui2').enable()
end
