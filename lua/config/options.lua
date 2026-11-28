-- Editor settings only. Nothing in here loads a plugin.
local opt = vim.opt
local g = vim.g

-- Leader keys ---------------------------------------------------------------
g.mapleader = " "
-- localleader is kept away from <space> so filetype plugins (vimtex, LaTeX)
-- can own <localleader>* without colliding with the space prefix.
g.maplocalleader = "\\"

-- Appearance ----------------------------------------------------------------
opt.termguicolors = true
opt.number = true
opt.relativenumber = false
opt.cursorline = false
opt.signcolumn = "yes"
opt.showcmd = true
opt.laststatus = 2
opt.showtabline = 1
opt.wrap = false
opt.scrolloff = 4
opt.pumheight = 12

-- Editing -------------------------------------------------------------------
opt.backspace = { "indent", "eol", "start" } -- was the legacy number '2'
opt.expandtab = true
opt.tabstop = 2
opt.shiftwidth = 2
opt.shiftround = true
opt.autoread = true
opt.autowrite = false -- was true: saved files as a side effect of :next/:tabnew
opt.clipboard = "unnamedplus"
opt.undofile = true -- persistent undo, one file per edited file
opt.undodir = vim.fn.stdpath("state") .. "/undo"
opt.jumpoptions = "stack"

-- Windows -------------------------------------------------------------------
opt.splitright = true
opt.splitbelow = true

-- Timing --------------------------------------------------------------------
opt.timeoutlen = 300 -- was 600: leader sequences felt sluggish
opt.ttimeoutlen = 10
opt.updatetime = 250

-- Folds ---------------------------------------------------------------------
-- nvim-ufo owns foldexpr/foldtext; these are only the defaults it expects.
opt.foldenable = true
opt.foldlevel = 99
opt.foldlevelstart = 99

-- Project-local overrides (.nvim.lua) are allowed. Neovim asks once per file
-- before trusting it, so this is safe.
opt.exrc = true

-- Neovim will not create undodir itself.
local undodir = vim.fn.stdpath("state") .. "/undo"
opt.undodir = undodir
if not (vim.uv or vim.loop).fs_stat(undodir) then
  pcall(vim.fn.mkdir, undodir, "p")
end
