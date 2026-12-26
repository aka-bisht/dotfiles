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
				ignore = { "*" },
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
	"cssls",
	"tailwindcss",
	"jsonls",
	"yamlls",
	"taplo",
	"bashls",
})
