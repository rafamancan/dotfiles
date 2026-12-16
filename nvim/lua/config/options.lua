-- Only what differs from LazyVim defaults:
-- https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua

vim.g.lazyvim_php_lsp = "intelephense"
vim.g.maplocalleader = " "
vim.g.autoformat = false -- format only on demand (<leader>cf)
vim.g.snacks_animate = false

local opt = vim.opt

-- Indentation: 4 spaces (PHP/Laravel)
opt.shiftwidth = 4
opt.tabstop = 4
opt.softtabstop = 4

-- Editing
opt.breakindent = true
opt.scrolloff = 8
opt.hlsearch = false
opt.clipboard = "unnamedplus" -- also over SSH (LazyVim disables it there)
opt.listchars = { trail = "·", tab = " »", nbsp = "␣" }

-- Files
opt.undodir = vim.env.HOME .. "/.vim/undodir"
opt.swapfile = false
opt.writebackup = false

-- UI / performance
opt.showtabline = 2
opt.updatetime = 100
opt.synmaxcol = 300
opt.redrawtime = 1500
opt.winborder = "rounded"

vim.filetype.add({ extension = { jsonc = "json" } })
