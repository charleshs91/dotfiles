-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Disable all animations
vim.g.snacks_animate = false

-- Enable relative line numbers
vim.opt.relativenumber = true

-- Disable swap file
vim.opt.swapfile = false

-- Line wrapping
vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.breakindent = true

-- Treat hyphenated words as one word
vim.opt.iskeyword:append("-")

-- Case-insensitive search, case-sensitive if pattern has uppercase
vim.opt.ignorecase = true
vim.opt.smartcase = true
