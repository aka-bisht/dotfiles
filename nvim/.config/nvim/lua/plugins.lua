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

-- =====
-- theme
-- =====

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

-- =====
-- mason
-- =====

require("mason").setup({
	ui = {
		border = "rounded",
		backdrop = 100,
	},
})

-- ==========
-- treesitter
-- ==========

require("nvim-treesitter").setup()

-- enable native tree-sitter highlighting & indentation
vim.api.nvim_create_autocmd("FileType", {
	callback = function(args)
		if pcall(vim.treesitter.start, args.buf) then
			vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end,
})

-- treesitter-textobjects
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

-- =======
-- conform
-- =======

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

-- ==========
-- mini-icons
-- ==========

require("mini.icons").setup()

-- ========
-- gitsigns
-- ========

require("gitsigns").setup()

-- ========
-- surround
-- ========

require("nvim-surround").setup()

-- =======
-- fzf-lua
-- =======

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

-- ===
-- oil
-- ===

require("oil").setup({
	default_file_explorer = true,
	view_options = { show_hidden = true },
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "oil",
	callback = function(args)
		local buf = args.buf
		local name = vim.api.nvim_buf_get_name(buf)

		-- real oil buffers should keep filetype=oil.
		if require("oil.util").parse_url(name) then
			return
		end

		-- oil's async load leaked onto a normal file buffer.
		local ft = vim.filetype.match({ buf = buf, filename = name }) or ""
		vim.bo[buf].syntax = ""
		vim.bo[buf].filetype = ft
		if ft ~= "" then
			pcall(vim.treesitter.start, buf)
		end
	end,
})

-- ===============
-- render-markdown
-- ===============

require("render-markdown").setup({
	heading = {
		backgrounds = {},
	},
	code = {
		border = "thin",
	},
})
