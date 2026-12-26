vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.cmd.packadd("nvim.undotree")
vim.cmd.packadd("nvim.difftool")

require("options")
require("autocmd")
require("plugins")
require("keymaps")
require("langser")
