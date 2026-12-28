-- Neovim on a blade: your options, keys and colors, no plugins.
-- Values come from config/nvim/init.lua.
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

vim.o.number = true
vim.o.mouse = 'a'
vim.o.breakindent = true
vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.signcolumn = 'yes'
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.o.inccommand = 'split'
vim.o.cursorline = true
vim.o.scrolloff = 10
vim.o.confirm = true
vim.o.termguicolors = true

-- Yank to the clipboard of the Mac you're sitting at. Paste stays inside
-- Neovim, because reading that clipboard makes Ghostty ask each time; use
-- Cmd-V for text from the Mac.
local osc52 = require 'vim.ui.clipboard.osc52'
local function paste() return vim.split(vim.fn.getreg '"', '\n') end
vim.g.clipboard = {
  name = 'OSC 52 copy only',
  copy = { ['+'] = osc52.copy '+', ['*'] = osc52.copy '*' },
  paste = { ['+'] = paste, ['*'] = paste },
}
vim.o.clipboard = 'unnamedplus'

vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
for _, k in ipairs { 'h', 'j', 'k', 'l' } do
  vim.keymap.set('n', '<C-' .. k .. '>', '<C-w><C-' .. k .. '>')
end

-- Only the color scheme is used from the full config; its init.lua isn't run.
vim.opt.rtp:append(vim.fn.expand '~/dotfiles/config/nvim')
vim.cmd.colorscheme 'subliminal-nightfall'
for _, g in ipairs { 'Normal', 'NormalNC', 'NormalFloat' } do
  vim.api.nvim_set_hl(0, g, { bg = 'NONE' })
end
