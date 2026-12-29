vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.cmd.packadd("nvim.undotree")
vim.cmd.packadd("nvim.difftool")

local function load(mod)
	local ok, err = pcall(require, mod)
	if not ok then
		vim.notify(("[nvim] failed to load %s: %s"):format(mod, tostring(err)), vim.log.levels.ERROR)
		return false
	end
	return true
end

load("options")
load("autocmd")
load("keymaps")
load("plugins")
load("langser")
