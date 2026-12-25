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
vim.o.timeoutlen = 500

-- ============
-- fuzzy-finder
-- ============

vim.o.wildmenu = true
vim.o.wildmode = "longest:full,full"
vim.o.wildoptions = "pum,fuzzy"

vim.o.findfunc = function(cmdarg, _)
	local cmd = { "fd", "--type", "f", "--color", "never", "--hidden", "--exclude", ".git" }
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
	virtual_text = true,
	update_in_insert = true,
	severity_sort = true,
})

-- ==========
-- statusline
-- ==========

vim.o.laststatus = 3
vim.o.showmode = false
vim.o.statusline =
	" %f %m%r %{get(b:,'gitsigns_head','')!=''?'['.b:gitsigns_head.']':''} %= %y | %{%v:lua.vim.diagnostic.status()%} | %l:%c "
