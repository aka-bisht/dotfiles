local kmap = vim.keymap.set

-- mode & general
kmap({ "i", "v", "s" }, "<M-j>", "<Esc>")
kmap("c", "<M-j>", "<C-c>")
kmap("n", "<Esc>", "<cmd>nohlsearch<CR>")
kmap("n", "ZZ", "<Nop>")
kmap("n", "ZQ", "<Nop>")
kmap("n", "-", function()
	local buf_name = vim.api.nvim_buf_get_name(0)
	local path = vim.uv.fs_stat(buf_name) and buf_name or vim.uv.cwd()
	require("mini.files").open(path, true)
end, { desc = "Open mini.files" })
kmap("n", "_", function()
	require("mini.files").open(vim.uv.cwd(), false)
end, { desc = "Open mini.files (cwd)" })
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
for _, key in ipairs({ "grn", "gra", "gri", "grr", "grt", "grx" }) do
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
kmap({ "n", "x" }, "<leader>hs", ":Gitsigns stage_hunk<CR>")
kmap({ "n", "x" }, "<leader>hr", ":Gitsigns reset_hunk<CR>")
kmap("n", "<leader>hp", "<cmd>Gitsigns preview_hunk<CR>")
kmap("n", "<leader>hb", "<cmd>Gitsigns blame_line<CR>")
kmap("n", "<leader>hd", "<cmd>Gitsigns diffthis<CR>")
kmap("n", "<leader>gs", "<cmd>FzfLua git_status<CR>")

-- lazygit
kmap("n", "<leader>gl", function()
	local function get_float_opts()
		local width = math.floor(vim.o.columns * 0.9)
		local height = math.floor((vim.o.lines - vim.o.cmdheight) * 0.9)
		return {
			relative = "editor",
			width = width,
			height = height,
			row = math.floor(((vim.o.lines - vim.o.cmdheight) - height) / 2),
			col = math.floor((vim.o.columns - width) / 2),
		}
	end

	local buf = vim.api.nvim_create_buf(false, true)
	local opts = vim.tbl_extend("force", get_float_opts(), {
		style = "minimal",
		border = "rounded",
	})

	local win = vim.api.nvim_open_win(buf, true, opts)
	vim.wo[win].winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder"
	vim.wo[win].wrap = false
	vim.wo[win].signcolumn = "no"

	local job_id
	local augroup = vim.api.nvim_create_augroup("LazygitFloat_" .. buf, { clear = true })

	local function cleanup()
		pcall(vim.api.nvim_del_augroup_by_id, augroup)
		if vim.api.nvim_win_is_valid(win) then
			vim.api.nvim_win_close(win, true)
		end
		if vim.api.nvim_buf_is_valid(buf) then
			vim.api.nvim_buf_delete(buf, { force = true })
		end
		vim.cmd("checktime")
	end

	vim.api.nvim_create_autocmd("VimResized", {
		group = augroup,
		callback = function()
			if vim.api.nvim_win_is_valid(win) then
				vim.api.nvim_win_set_config(win, get_float_opts())
			end
		end,
	})

	vim.api.nvim_create_autocmd("WinClosed", {
		group = augroup,
		pattern = tostring(win),
		once = true,
		callback = function()
			if job_id and job_id > 0 then
				vim.fn.jobstop(job_id)
			end
		end,
	})

	vim.defer_fn(function()
		if not vim.api.nvim_win_is_valid(win) then
			return
		end

		job_id = vim.fn.jobstart({ "lazygit" }, {
			term = true,
			env = { COLORFGBG = "15;0" },
			on_exit = cleanup,
		})

		if job_id <= 0 then
			cleanup()
			vim.notify("Failed to start lazygit", vim.log.levels.ERROR)
			return
		end

		vim.cmd.startinsert()

		-- force a second geometry sync after lazygit initializes its TUI
		vim.defer_fn(function()
			if vim.api.nvim_win_is_valid(win) then
				vim.api.nvim_win_set_config(win, get_float_opts())
			end
		end, 50)
	end, 20)
end, { desc = "Open lazygit" })
