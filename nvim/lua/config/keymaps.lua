vim.keymap.set("n", "-", "<cmd>Oil --float<CR>")
vim.keymap.set("n", "\\", "<cmd>vsplit<CR>")
vim.keymap.set("n", "<leader>bd", "<cmd>bdelete<CR>")

-- window movement
vim.keymap.set("n", "<C-h>", "<C-w>h", { noremap = true, silent = true })
vim.keymap.set("n", "<C-j>", "<C-w>j", { noremap = true, silent = true })
vim.keymap.set("n", "<C-k>", "<C-w>k", { noremap = true, silent = true })
vim.keymap.set("n", "<C-l>", "<C-w>l", { noremap = true, silent = true })

vim.keymap.set("n", "<C-i>", function()
	vim.lsp.buf.signature_help()
end)

if vim.g.neovide then
	local function set_font_size(delta)
		local height = tonumber(vim.o.guifont:match(":h(%d+)")) or 15
		height = math.max(8, math.min(40, height + delta))
		vim.o.guifont = "FiraCode Nerd Font:h" .. height
	end
	vim.keymap.set("n", "<C-=>", function()
		set_font_size(1)
	end)
	vim.keymap.set("n", "<C-->", function()
		set_font_size(-1)
	end)
	vim.keymap.set("n", "<C-0>", function()
		vim.o.guifont = "FiraCode Nerd Font:h15"
	end)
end
