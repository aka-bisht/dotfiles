local augroup = vim.api.nvim_create_augroup("UserAutocmds", { clear = true })

-- disable lsp semantic tokens globally
vim.api.nvim_create_autocmd("LspAttach", {
	group = augroup,
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		if client then
			client.server_capabilities.semanticTokensProvider = nil
		end
	end,
})

-- close utility windows (help, quickfix, man) with 'q'
vim.api.nvim_create_autocmd("FileType", {
	group = augroup,
	pattern = { "help", "qf", "man", "checkhealth" },
	callback = function(event)
		vim.bo[event.buf].buflisted = false
		vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = event.buf, silent = true })
	end,
})

-- auto-resize splits when terminal window changes size
vim.api.nvim_create_autocmd("VimResized", {
	group = augroup,
	callback = function()
		vim.cmd("tabdo wincmd =")
	end,
})
