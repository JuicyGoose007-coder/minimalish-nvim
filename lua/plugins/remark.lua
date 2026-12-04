require("remark").setup({})

local map = function(mode, lhs, rhs, desc)
	vim.keymap.set(mode, lhs, rhs, { desc = desc })
end

map("n", "<leader>rc", "<Cmd>RemarkComment<CR>", "Comment line")
-- ":" not <Cmd>: from visual mode, ":" fills in '<,'> so the
-- command gets the selected lines as its range
map("x", "<leader>rc", ":RemarkComment<CR>", "Comment selection")
map("n", "<leader>rf", "<Cmd>RemarkComment!<CR>", "Comment file")
map("n", "<leader>re", "<Cmd>RemarkEdit<CR>", "Edit comment")
map("n", "<leader>rx", "<Cmd>RemarkDelete<CR>", "Delete comment")
map("n", "<leader>rl", "<Cmd>RemarkComments<CR>", "List comments")
map("n", "<leader>rv", "<Cmd>RemarkView<CR>", "View review")
map("n", "<leader>rd", "<Cmd>RemarkDone<CR>", "Copy review")
