local kmap = vim.keymap.set

-- mode & general
kmap({ "i", "v", "s" }, "<M-j>", "<Esc>")
kmap("c", "<M-j>", "<C-c>")
kmap("n", "<Esc>", "<cmd>nohlsearch<CR>")
kmap("n", "ZZ", "<Nop>")
kmap("n", "ZQ", "<Nop>")
kmap("n", "-", "<cmd>Oil<CR>")
kmap("n", "<leader>u", "<cmd>Undotree<CR>")
kmap("n", "<leader>mr", "<cmd>RenderMarkdown toggle<CR>")

-- split movement
kmap("n", "<C-h>", "<C-w>h")
kmap("n", "<C-j>", "<C-w>j")
kmap("n", "<C-k>", "<C-w>k")
kmap("n", "<C-l>", "<C-w>l")
kmap("n", "<S-h>", "<cmd>bprevious<CR>")
kmap("n", "<S-l>", "<cmd>bnext<CR>")
kmap("n", "<M-k>", "<cmd>bdelete<CR>")

-- split resizing & zoom
kmap("n", "<C-S-h>", "<cmd>vertical resize -5<CR>")
kmap("n", "<C-S-l>", "<cmd>vertical resize +5<CR>")
kmap("n", "<C-S-j>", "<cmd>resize +5<CR>")
kmap("n", "<C-S-k>", "<cmd>resize -5<CR>")
kmap("n", "<leader>w=", function()
	vim.cmd("wincmd =")
	vim.w.zoomed = false
end)
kmap("n", "<leader>wm", function()
	vim.cmd(vim.w.zoomed and "wincmd =" or "wincmd _ | wincmd |")
	vim.w.zoomed = not vim.w.zoomed
end)

-- popup completion cycling
kmap("i", "<Tab>", function()
	return vim.fn.pumvisible() == 1 and "<C-n>" or "<Tab>"
end, { expr = true })
kmap("i", "<S-Tab>", function()
	return vim.fn.pumvisible() == 1 and "<C-p>" or "<S-Tab>"
end, { expr = true })

-- remove built-in gr* defaults
for _, key in ipairs({ "grn", "gra", "gri", "grr", "grt" }) do
	pcall(vim.keymap.del, "n", key)
end
pcall(vim.keymap.del, "x", "gra")

-- fuzzy pickers & lsp
kmap("n", "<leader>ff", "<cmd>FzfLua files<CR>")
kmap("n", "<leader>fg", "<cmd>FzfLua live_grep<CR>")
kmap("n", "<leader>fb", "<cmd>FzfLua buffers<CR>")
kmap("n", "<leader>fd", "<cmd>FzfLua diagnostics_document<CR>")
kmap("n", "gd", "<cmd>FzfLua lsp_definitions<CR>")
kmap("n", "gr", "<cmd>FzfLua lsp_references<CR>")
kmap("n", "<leader>li", "<cmd>FzfLua lsp_implementations<CR>")
kmap("n", "<leader>lt", "<cmd>FzfLua lsp_typedefs<CR>")
kmap("n", "<leader>rn", vim.lsp.buf.rename)
kmap({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action)

-- git hunks & diff view
kmap("n", "]c", function()
	if vim.wo.diff then
		vim.cmd.normal({ "]c", bang = true })
	else
		require("gitsigns").nav_hunk("next")
	end
end)
kmap("n", "[c", function()
	if vim.wo.diff then
		vim.cmd.normal({ "[c", bang = true })
	else
		require("gitsigns").nav_hunk("prev")
	end
end)
kmap("n", "<leader>hs", "<cmd>Gitsigns stage_hunk<CR>")
kmap("n", "<leader>hr", "<cmd>Gitsigns reset_hunk<CR>")
kmap("n", "<leader>hp", "<cmd>Gitsigns preview_hunk<CR>")
kmap("n", "<leader>hb", "<cmd>Gitsigns blame_line<CR>")
kmap("n", "<leader>hd", "<cmd>Gitsigns diffthis<CR>")
kmap("n", "<leader>gs", "<cmd>FzfLua git_status<CR>")
