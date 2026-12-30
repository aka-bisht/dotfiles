-- =======
-- plugins
-- =======

vim.pack.add({
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/mellow-theme/mellow.nvim",
	"https://github.com/meanderingprogrammer/render-markdown.nvim",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/nvim-mini/mini.files",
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

-- ==========
-- mini.files
-- ==========

try("mini.files.setup", function()
	local MiniFiles = require("mini.files")
	local show_dotfiles = true

	local toggle_dotfiles = function()
		show_dotfiles = not show_dotfiles
		MiniFiles.refresh({
			content = {
				filter = show_dotfiles and function()
					return true
				end or function(e)
					return not vim.startswith(e.name, ".")
				end,
			},
		})
	end

	MiniFiles.setup({
		mappings = {
			close = "q",
			go_in = "l",
			go_in_plus = "<CR>",
			go_out = "h",
			go_out_plus = "-",
			reveal_cwd = "",
			synchronize = "<leader>w",
			show_help = "g?",
		},
		options = { use_as_default_explorer = true },
		windows = { preview = true },
	})

	vim.api.nvim_create_autocmd("User", {
		pattern = "MiniFilesBufferCreate",
		callback = function(args)
			vim.keymap.set("n", "g.", toggle_dotfiles, { buffer = args.data.buf_id, desc = "Toggle dotfiles" })
		end,
	})
end)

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
