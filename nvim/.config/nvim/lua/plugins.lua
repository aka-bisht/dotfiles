-- =======
-- plugins
-- =======

vim.pack.add({
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/mellow-theme/mellow.nvim",
	"https://github.com/meanderingprogrammer/render-markdown.nvim",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/folke/sidekick.nvim",
	"https://github.com/folke/which-key.nvim",
	"https://github.com/nvim-mini/mini.files",
	"https://github.com/nvim-treesitter/nvim-treesitter",
	"https://github.com/stevearc/conform.nvim",
	"https://github.com/nvim-mini/mini.pairs",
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
	local prettier = { "prettierd", "prettier", stop_after_first = true }

	require("conform").setup({
		format_on_save = {
			timeout_ms = 500,
			lsp_format = "fallback",
		},
		formatters_by_ft = {
			lua = { "stylua" },
			go = { "goimports", "gofmt" },
			python = { "ruff_fix", "ruff_format" },
			javascript = prettier,
			javascriptreact = prettier,
			typescript = prettier,
			typescriptreact = prettier,
			html = prettier,
			css = prettier,
			scss = prettier,
			json = prettier,
			jsonc = prettier,
			yaml = prettier,
			markdown = prettier,
			sh = { "shfmt" },
			bash = { "shfmt" },
			toml = { "tombi" },
			sql = { "sqruff" },
			graphql = prettier,
			proto = { "buf" },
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

-- ==========
-- mini.pairs
-- ==========

try("mini.pairs.setup", function()
	require("mini.pairs").setup()
end)

-- ========
-- sidekick
-- ========

try("sidekick.setup", function()
	require("sidekick").setup({
		nes = { enabled = false }, -- disable copilot next edit suggestions
		cli = {
			picker = "fzf-lua",
			mux = {
				backend = "tmux",
				enabled = true,
			},
		},
	})

	-- toggle crush
	vim.keymap.set("n", "<leader>ac", function()
		require("sidekick.cli").toggle({ name = "crush", focus = true })
	end, { desc = "Toggle Crush CLI" })

	-- safely kill the current project's sidekick crush tmux session
	vim.keymap.set("n", "<leader>ax", function()
		local target = require("sidekick.cli.session").sid({ tool = "crush" })
		require("sidekick.cli").close({ name = "crush", all = true })
		vim.schedule(function()
			vim.fn.system({ "tmux", "kill-session", "-t", "=" .. target })
			vim.notify(
				vim.v.shell_error == 0 and ("Killed %s"):format(target) or "No Crush tmux session for this project",
				vim.log.levels.INFO
			)
		end)
	end, { desc = "Kill Crush tmux session" })

	-- send current cursor position in normal mode, selection in visual mode
	vim.keymap.set("n", "<leader>at", function()
		require("sidekick.cli").send({ msg = "{this}", filter = { name = "crush" } })
	end, { desc = "Send this to Crush" })
	vim.keymap.set("x", "<leader>at", function()
		require("sidekick.cli").send({ msg = "{selection}", filter = { name = "crush" } })
	end, { desc = "Send selection to Crush" })

	-- send current file lsp diagnostics
	vim.keymap.set("n", "<leader>ad", function()
		require("sidekick.cli").send({ prompt = "diagnostics", filter = { name = "crush" } })
	end, { desc = "Send file diagnostics to Crush" })

	-- open prompt picker (explain, fix, review, tests, etc.)
	vim.keymap.set({ "n", "x" }, "<leader>ap", function()
		require("sidekick.cli").prompt({
			cb = function(_, text)
				if text then
					require("sidekick.cli").send({ text = text, filter = { name = "crush" } })
				end
			end,
		})
	end, { desc = "Sidekick prompt picker" })
end)

-- =========
-- which-key
-- =========

try("which-key.setup", function()
	local wk = require("which-key")
	wk.setup({
		preset = "helix",
		delay = 250,
		win = {
			border = "rounded",
		},
	})

	wk.add({
		-- leader groups
		{ "<leader>a", group = "ai (crush)", icon = { icon = " ", color = "cyan" } },
		{ "<leader>f", group = "find (fzf)", icon = { icon = " ", color = "blue" } },
		{ "<leader>g", group = "git", icon = { icon = " ", color = "orange" } },
		{ "<leader>h", group = "git hunks", mode = { "n", "x" }, icon = { icon = " ", color = "green" } },
		{ "<leader>l", group = "lsp", icon = { icon = " ", color = "purple" } },
		{ "<leader>m", group = "markdown", icon = { icon = " ", color = "yellow" } },
		{ "<leader>w", group = "window", icon = { icon = " ", color = "azure" } },

		-- descriptions for your existing keymaps.lua entries
		{ "<leader>u", desc = "Toggle Undotree" },
		{ "<leader>mr", desc = "Toggle RenderMarkdown" },
		{ "<leader>w=", desc = "Equalize splits" },
		{ "<leader>wm", desc = "Toggle split zoom" },
		{ "<leader>ff", desc = "Find files" },
		{ "<leader>fg", desc = "Live grep" },
		{ "<leader>fb", desc = "Find buffers" },
		{ "<leader>fd", desc = "Document diagnostics" },
		{ "<leader>li", desc = "LSP implementations" },
		{ "<leader>lt", desc = "LSP type definitions" },
		{ "<leader>rn", desc = "LSP rename" },
		{ "<leader>ca", desc = "LSP code action", mode = { "n", "x" } },
		{ "<leader>hs", desc = "Stage hunk", mode = { "n", "x" } },
		{ "<leader>hr", desc = "Reset hunk", mode = { "n", "x" } },
		{ "<leader>hp", desc = "Preview hunk" },
		{ "<leader>hb", desc = "Blame line" },
		{ "<leader>hd", desc = "Diff this" },
		{ "<leader>gs", desc = "Git status (fzf)" },
		{ "<leader>gl", desc = "Open lazygit" },
		{ "gd", desc = "LSP definitions" },
		{ "gr", desc = "LSP references" },
		{ "]c", desc = "Next git hunk" },
		{ "[c", desc = "Previous git hunk" },
	})
end)
