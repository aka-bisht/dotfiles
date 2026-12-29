-- =======
-- plugins
-- =======

vim.pack.add({
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/mellow-theme/mellow.nvim",
	"https://github.com/meanderingprogrammer/render-markdown.nvim",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/stevearc/oil.nvim",
	"https://github.com/nvim-treesitter/nvim-treesitter",
	"https://github.com/stevearc/conform.nvim",
	"https://github.com/nvim-mini/mini.icons",
	"https://github.com/lewis6991/gitsigns.nvim",
	"https://github.com/nvim-treesitter/nvim-treesitter-textobjects",
	"https://github.com/ibhagwan/fzf-lua",
	"https://github.com/kylechui/nvim-surround",
})

local function try(label, fn)
	local ok, err = xpcall(fn, debug.traceback)
	if not ok then
		vim.notify(("[nvim] %s failed:\n%s"):format(label, err), vim.log.levels.ERROR)
	end
	return ok
end

-- =====
-- theme
-- =====

try("mellow.colorscheme", function()
	-- theme specific
	vim.g.mellow_italic_comments = false
	vim.g.mellow_italic_functions = false
	vim.g.mellow_italic_keywords = false
	vim.g.mellow_italic_booleans = false
	vim.g.mellow_italic_variables = false

	vim.g.mellow_highlight_overrides = {
		-- cursor & matching brackets
		["Cursor"] = { fg = "#161617", bg = "#c9c7cd" },
		["TermCursor"] = { fg = "#161617", bg = "#c9c7cd" },
		["MatchParen"] = { fg = "#c9c7cd", bg = "#353539" },

		-- unified windows & floating windows
		["NormalNC"] = { fg = "#c9c7cd", bg = "#161617" },
		["NormalFloat"] = { fg = "#c9c7cd", bg = "#161617" },
		["FloatBorder"] = { fg = "#43434c", bg = "#161617" },
		["FloatTitle"] = { fg = "#908e96", bg = "#161617" },
	}

	vim.cmd.colorscheme("mellow")
end)

-- =====
-- mason
-- =====

try("mason.setup", function()
	require("mason").setup({
		ui = {
			border = "rounded",
			backdrop = 100,
		},
	})
end)

-- ==========
-- treesitter
-- ==========

try("nvim-treesitter.setup", function()
	require("nvim-treesitter").setup()

	-- enable native tree-sitter highlighting & indentation
	local treesitter_group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true })
	vim.api.nvim_create_autocmd("FileType", {
		group = treesitter_group,
		callback = function(args)
			if pcall(vim.treesitter.start, args.buf) then
				vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end
		end,
	})
end)

-- treesitter-textobjects
try("nvim-treesitter-textobjects.setup", function()
	require("nvim-treesitter-textobjects").setup({
		select = { lookahead = true },
	})

	local ts_select = require("nvim-treesitter-textobjects.select")
	for key, query in pairs({
		["af"] = "@function.outer",
		["if"] = "@function.inner",
		["ac"] = "@class.outer",
		["ic"] = "@class.inner",
	}) do
		vim.keymap.set({ "x", "o" }, key, function()
			ts_select.select_textobject(query, "textobjects")
		end)
	end
end)

-- =======
-- conform
-- =======

try("conform.setup", function()
	require("conform").setup({
		format_on_save = {
			timeout_ms = 500,
			lsp_format = "fallback",
		},
		formatters_by_ft = {
			lua = { "stylua" },
			go = { "goimports", "gofumpt" },
			python = { "ruff_fix", "ruff_format" },
			javascript = { "prettierd" },
			javascriptreact = { "prettierd" },
			typescript = { "prettierd" },
			typescriptreact = { "prettierd" },
			html = { "prettierd" },
			css = { "prettierd" },
			scss = { "prettierd" },
			json = { "prettierd" },
			jsonc = { "prettierd" },
			yaml = { "prettierd" },
			markdown = { "prettierd" },
			sh = { "shfmt" },
			bash = { "shfmt" },
			toml = { "tombi" },
		},
	})
end)

-- ==========
-- mini-icons
-- ==========

try("mini.icons.setup", function()
	require("mini.icons").setup()
end)

-- ========
-- gitsigns
-- ========

try("gitsigns.setup", function()
	require("gitsigns").setup()
end)

-- ========
-- surround
-- ========

try("nvim-surround.setup", function()
	require("nvim-surround").setup()
end)

-- =======
-- fzf-lua
-- =======

try("fzf-lua.setup", function()
	require("fzf-lua").setup({
		winopts = {
			backdrop = 100,
		},
		hls = {
			normal = "NormalFloat",
			border = "FloatBorder",
			title = "FloatTitle",
			preview_normal = "NormalFloat",
			preview_border = "FloatBorder",
			preview_title = "FloatTitle",
		},
		fzf_colors = {
			true,
			["bg"] = { "bg", "NormalFloat" },
			["bg+"] = { "bg", "CursorLine" },
			["gutter"] = { "bg", "NormalFloat" },
		},
	})
end)

-- ===
-- oil
-- ===

if
	try("oil.setup", function()
		require("oil").setup({
			default_file_explorer = true,
			view_options = { show_hidden = true },
		})
	end)
then
	local oil_util = require("oil.util")
	local oil_config = require("oil.config")
	local oil_guard_group = vim.api.nvim_create_augroup("UserOilLeakGuard", { clear = true })

	local function undo_leaked_oil_state(buf)
		for lhs, rhs in pairs(oil_config.keymaps) do
			if rhs ~= false then
				for _, mode in ipairs({ "n", "x", "o" }) do
					pcall(vim.keymap.del, mode, lhs, { buffer = buf })
				end
			end
		end

		if vim.bo[buf].buftype ~= "acwrite" and vim.b[buf].EditorConfig_disable ~= 1 then
			return
		end

		for _, win in ipairs(vim.fn.win_findbuf(buf)) do
			for opt, oil_value in pairs(oil_config.win_options) do
				if vim.api.nvim_get_option_value(opt, { win = win }) == oil_value then
					vim.api.nvim_set_option_value(
						opt,
						vim.api.nvim_get_option_value(opt, { scope = "global" }),
						{ win = win }
					)
				end
			end
		end

		vim.bo[buf].buftype = ""
		vim.bo[buf].buflisted = true
		vim.bo[buf].swapfile = vim.api.nvim_get_option_value("swapfile", { scope = "global" })
		vim.bo[buf].bufhidden = vim.api.nvim_get_option_value("bufhidden", { scope = "global" })
		vim.b[buf].EditorConfig_disable = nil
	end

	vim.api.nvim_create_autocmd("FileType", {
		group = oil_guard_group,
		pattern = "oil",
		callback = function(args)
			local buf = args.buf
			if not vim.api.nvim_buf_is_valid(buf) or not vim.api.nvim_buf_is_loaded(buf) then
				return
			end

			local name = vim.api.nvim_buf_get_name(buf)
			if name == "" then
				return
			end

			local scheme = oil_util.parse_url(name)
			if scheme and (oil_config.adapters[scheme] or oil_config.adapter_aliases[scheme]) then
				return
			end

			local ft = vim.filetype.match({ buf = buf, filename = name }) or ""
			if ft == "oil" then
				return
			end

			undo_leaked_oil_state(buf)
			if ft == "" then
				vim.bo[buf].syntax = ""
				vim.bo[buf].filetype = ""
			else
				vim.bo[buf].filetype = ft
			end
		end,
	})
end

-- ===============
-- render-markdown
-- ===============

try("render-markdown.setup", function()
	require("render-markdown").setup({
		heading = {
			backgrounds = {},
		},
		code = {
			border = "thin",
		},
	})
end)
