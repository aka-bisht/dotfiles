vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.cmd.packadd("nvim.undotree")
vim.cmd.packadd("nvim.difftool")

require("autocmd")
require("options")
require("plugins")
require("keymaps")
require("langser")
