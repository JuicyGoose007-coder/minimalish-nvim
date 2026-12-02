-- snacks require()s each module lazily, so anything left out here
-- is never loaded at all.
require("snacks").setup({
	bigfile = { enabled = true },
	notifier = { enabled = true },
	words = { enabled = true },
	lazygit = { enabled = true },
	explorer = { enabled = true },
	picker = {
		enabled = true,
		ui_select = true,
		sources = { explorer = { hidden = true } },
	},

	-- signcolumn=yes gives one slot, so a diagnostic sign hides the git sign on
	-- the same line. This splits the gutter and puts git signs right of the number.
	statuscolumn = { enabled = true },

	-- Displays image files using the Kitty graphics protocol.
	-- Snacks uses ImageMagick to convert formats as needed.
	image = { enabled = true },

	indent = {
		enabled = true,
		-- Scope guides animate by default, redrawing on every cursor
		-- move. Flip this to true to try it.
		animate = { enabled = false },
	},

	dashboard = {
		enabled = true,
		-- Default sections include "startup", which hard-requires
		-- lazy.stats and throws under vim.pack, killing the render.
		sections = {
			{ section = "header" },
			{ section = "keys", gap = 1, padding = 1 },
		},
		preset = {
			keys = {
				{
					icon = " ",
					key = "n",
					desc = "New File",
					action = function()
						vim.ui.input({ prompt = "New File: ", completion = "file" }, function(path)
							if not path or path == "" then
								return
							end
							path = vim.fs.normalize(path)
							vim.fn.mkdir(vim.fs.dirname(path), "p")
							vim.cmd.edit(vim.fn.fnameescape(path))
						end)
					end,
				},
				{
					icon = " ",
					key = "f",
					desc = "Find File",
					action = ":lua Snacks.dashboard.pick('files')",
				},
				{
					icon = " ",
					key = "g",
					desc = "Find Text",
					action = ":lua Snacks.dashboard.pick('grep')",
				},
				{
					icon = " ",
					key = "r",
					desc = "Recent Files",
					action = ":lua Snacks.dashboard.pick('recent')",
				},
				{
					icon = " ",
					key = "p",
					desc = "Jump to Project",
					action = ":lua Snacks.dashboard.pick('zoxide')",
				},
				{
					icon = " ",
					key = "c",
					desc = "Config",
					action = ":lua Snacks.dashboard.pick('files', { cwd = vim.fn.stdpath('config') })",
				},
				{
					icon = " ",
					key = "u",
					desc = "Update Packages",
					action = function()
						vim.pack.update()
					end,
				},
				{
					icon = " ",
					key = "q",
					desc = "Quit",
					action = ":qa",
				},
			},
		},
	},
})

vim.keymap.set("n", "<leader>G", function()
	Snacks.lazygit()
end, { desc = "Lazygit" })

vim.keymap.set("n", "<leader>e", function()
	Snacks.explorer()
end, { desc = "File explorer" })

vim.keymap.set({ "n", "t" }, "<C-Space>j", function()
	Snacks.terminal.toggle()
end, { desc = "Toggle scratch terminal" })

vim.keymap.set("n", "<leader>n", function()
	Snacks.notifier.show_history()
end, { silent = true, desc = "Notification history" })

vim.keymap.set("n", "<leader>N", function()
	Snacks.notifier.hide()
end, { silent = true, desc = "Dismiss notifications" })
