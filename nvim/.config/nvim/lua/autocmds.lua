vim.api.nvim_create_autocmd("FileType", {
  pattern = "snacks_picker_input",
  callback = function()
    vim.b.completion = false -- Disables native completion for the buffer
    vim.o.autocomplete = false
  end,
})

-- snacks.quickfile only starts treesitter for the buffer open at startup;
-- filetypes without a bundled ftplugin (cook, yaml, ...) stay unhighlighted
-- when opened later. Cooklang setup lives in lua/cook.lua.

-- Highlight selection on yank
vim.api.nvim_create_autocmd("TextYankPost", {
	group = vim.api.nvim_create_augroup("highlight_yank", { clear = true }),
	pattern = "*",
	desc = "highlight selection on yank",
	callback = function()
		vim.highlight.on_yank({ timeout = 200, visual = true })
	end,
})
