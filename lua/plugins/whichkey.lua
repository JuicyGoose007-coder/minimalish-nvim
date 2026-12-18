require("which-key").setup({
	preset = "modern",
	delay = 0,
	spec = {
		{ "<leader>a", group = "ai" },
		{ "<leader>b", group = "buffers" },
		{ "<leader>d", group = "diff" },
		{ "<leader>h", group = "git hunk" },
		{ "<leader>s", group = "search" },
		{ "<leader>v", group = "Harpoon" },
		{ "<leader>x", group = "diagnostics" },
		{ "<leader>r", group = "replace/review" },
		{ "<leader>|", group = "splits" },
	},
	icons = { keys = { Bar = "|" } },
})

-- Only what is local to this buffer: gitsigns' hunk
-- keys, LSP defaults.
vim.keymap.set("n", "<leader>?", function()
	require("which-key").show({ global = false })
end, { silent = true, desc = "Buffer keymaps" })
