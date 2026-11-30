-- Neovim config entry point. Requires Neovim >= 0.12 (uses vim.pack).

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("core.options")
require("core.keymaps")
require("core.autocmds")
require("plugins")
require("lsp")
require("core.statusline")
