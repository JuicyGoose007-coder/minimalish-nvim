-- zdiff has no setup() and no default mappings.
vim.keymap.set("n", "<leader>hz", "<Cmd>Zdiff<CR>", { desc = "Diff all changes" })
vim.keymap.set("n", "<leader>hm", "<Cmd>Zdiff main<CR>", { desc = "Diff branch vs main" })

-- Keys inside the diff view only. remark refuses to comment in this
-- buffer, so <CR> to the real line first, then <C-o> back.
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("zdiff_keymaps", { clear = true }),
	pattern = "zdiff",
	callback = function(ev)
		local map = function(lhs, rhs, desc)
			vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
		end

		map("<CR>", "<Cmd>ZdiffOpen<CR>", "Open source line")
		map("<Tab>", "<Cmd>ZdiffToggle<CR>", "Expand/collapse file")
		map("R", "<Cmd>ZdiffRefresh<CR>", "Refresh diff")
		map("q", "<Cmd>bdelete<CR>", "Close diff")
	end,
})
