vim.loader.enable()

local global = vim.g
local o = vim.o
local opt = vim.opt

global.mapleader = ' '
global.maplocalleader = " "

o.showtabline = 1

opt.backspace = '2'
opt.showcmd = true
opt.laststatus = 2
opt.autowrite = true
opt.wrap = false
-- opt.cursorline = true
opt.cursorline = false
opt.autoread = true
opt.tabstop = 2
opt.shiftwidth = 2
opt.shiftround = true
opt.expandtab = true
opt.clipboard = "unnamedplus"
opt.number = true
opt.relativenumber = false
opt.termguicolors = true
opt.scrolloff = 0
opt.foldlevelstart = 99
opt.timeoutlen = 600
-- opt.shell = 'D:/Software/WezTerm/wezterm-gui.exe'



-- vim.api.nvim_set_hl(0, 'LineNr', { fg = '#888888', ctermfg = 'darkgrey', ctermbg = 'lightgrey' })

require("keymaps")
require("autocmds")
require("utils")
require('lazy_load')
require("project_setup")

-- The colorscheme must be applied after lazy.nvim has put the theme plugin on
-- the runtime path, so it lives at the end instead of next to the options.
vim.g.theme = 'dark'
vim.cmd[[set background=dark]]
if not pcall(vim.cmd.colorscheme, 'sonokai') then
  vim.cmd.colorscheme('default')
end
