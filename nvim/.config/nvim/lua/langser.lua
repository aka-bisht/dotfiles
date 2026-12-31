-- =======
-- langser
-- =======

vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			runtime = { version = "LuaJIT" },
			diagnostics = {
				globals = { "vim" },
			},
			workspace = {
				checkThirdParty = false,
				library = {
					vim.env.VIMRUNTIME,
				},
			},
		},
	},
})

vim.lsp.config("basedpyright", {
	settings = {
		basedpyright = {
			analysis = {
				typeCheckingMode = "standard",
				diagnosticMode = "openFilesOnly",
				exclude = { "**/node_modules", "**/.venv", "**/venv", "**/__pycache__" },
			},
		},
	},
})

vim.lsp.enable({
	"lua_ls",
	"gopls",
	"basedpyright",
	"ruff",
	"vtsls",
	"marksman",
	"html",
	"buf_ls",
	"docker_language_server",
	"cssls",
	"graphql",
	"tailwindcss",
	"jsonls",
	"yamlls",
	"postgres_lsp",
	"tombi",
	"bashls",
})
