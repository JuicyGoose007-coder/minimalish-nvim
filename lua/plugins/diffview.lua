-- Side-by-side diffs (old left, new right) with a file panel, like VS Code.
local actions = require("diffview.actions")

-- Nvim 0.12's default diffopt already has histogram, indent-heuristic,
-- inline:char and linematch. Just draw filler lines as diagonal hatching.
vim.opt.fillchars:append({ diff = "╱" })

require("diffview").setup({
	enhanced_diff_hl = true, -- highlight the changed words inside a line
	view = {
		merge_tool = { layout = "diff3_mixed" },
	},
	keymaps = {
		view = { { "n", "q", "<Cmd>DiffviewClose<CR>", { desc = "Close diff" } } },
		file_panel = {
			{ "n", "q", "<Cmd>DiffviewClose<CR>", { desc = "Close diff" } },
			{ "n", "<Tab>", actions.select_next_entry, { desc = "Next file" } },
		},
		file_history_panel = { { "n", "q", "<Cmd>DiffviewClose<CR>", { desc = "Close history" } } },
	},
})

local map = function(lhs, rhs, desc)
	vim.keymap.set("n", lhs, rhs, { desc = desc })
end

map("<leader>hv", "<Cmd>DiffviewOpen<CR>", "Diff view (working tree)")
map("<leader>hV", "<Cmd>DiffviewOpen main...HEAD<CR>", "Diff view (branch vs main)")
map("<leader>hf", "<Cmd>DiffviewFileHistory %<CR>", "File history")
map("<leader>hF", "<Cmd>DiffviewFileHistory<CR>", "Repo history")
