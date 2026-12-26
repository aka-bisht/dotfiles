-- ============================
-- line numbers & visual guides
-- ============================

vim.o.number = true
vim.o.signcolumn = "yes"
vim.o.relativenumber = true
vim.o.scrolloff = 8
vim.o.cursorline = true
vim.o.sidescrolloff = 8
vim.o.wrap = false
vim.o.termguicolors = true

-- ==================
-- indentation & tabs
-- ==================

vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.tabstop = 4
vim.o.softtabstop = 4
vim.o.smartindent = true

-- ======
-- search
-- ======

vim.o.smartcase = true
vim.o.ignorecase = true
vim.o.hlsearch = true
vim.o.incsearch = true

-- ===============
-- split & windows
-- ===============

vim.o.splitright = true
vim.o.splitbelow = true
vim.o.winborder = "rounded"

-- =======================
-- files, undo & clipboard
-- =======================

vim.o.clipboard = "unnamedplus"
vim.o.undofile = true
vim.o.swapfile = false
vim.o.autoread = true
vim.o.updatetime = 250
vim.o.timeoutlen = 1000

-- ============
-- fuzzy-finder
-- ============

vim.o.wildmenu = true
vim.o.wildmode = "longest:full,full"
vim.o.wildoptions = "pum,fuzzy"

vim.o.findfunc = function(cmdarg, _)
	local cmd = { "fd", "--type", "f", "--color", "never", "--hidden", "--full-path", "--exclude", ".git" }
	if cmdarg ~= "" then
		table.insert(cmd, cmdarg)
	end
	return vim.fn.systemlist(cmd)
end

vim.o.grepprg = "rg --vimgrep --smart-case --hidden --glob '!.git'"
vim.o.grepformat = "%f:%l:%c:%m"

-- =========================
-- autocomplete & diagnostic
-- =========================

vim.o.completeopt = "menu,menuone,noselect,fuzzy"
vim.o.autocomplete = true
vim.o.pumheight = 10
vim.diagnostic.config({
	virtual_text = {
		current_line = true,
		prefix = function(_, i)
			return i == 1 and "● " or ""
		end,
	},
	update_in_insert = true,
	severity_sort = true,
})

-- ==========
-- statusline
-- ==========

vim.o.laststatus = 3
vim.o.showmode = false
_G.statusline_icon = function()
	local mini_icons = package.loaded["mini.icons"]
	if not mini_icons then
		return ""
	end
	local name = vim.fn.expand("%:t")
	if name == "" then
		return ""
	end
	local icon = mini_icons.get("file", name)
	return icon and (icon .. " ") or ""
end

vim.o.statusline =
	" %{v:lua.statusline_icon()}%f %m%r %{get(b:,'gitsigns_head','')!=''?'['.b:gitsigns_head.']':''} %= %y | %{%v:lua.vim.diagnostic.status()%} | %l:%c "
