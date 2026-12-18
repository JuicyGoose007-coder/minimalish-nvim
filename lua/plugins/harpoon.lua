local harpoon = require("harpoon")

harpoon:setup()

vim.keymap.set("n", "<leader>va", function()
	harpoon:list():add()
end, { desc = "Pin current file" })

vim.keymap.set("n", "<leader>vv", function()
	harpoon.ui:toggle_quick_menu(harpoon:list())
end, { desc = "Toggle Harpoon menu" })

for slot = 1, 4 do
	vim.keymap.set("n", "<leader>v" .. slot, function()
		harpoon:list():select(slot)
	end, { desc = "Jump to pinned file " .. slot })
end

vim.keymap.set("n", "<leader>vp", function()
	harpoon:list():prev()
end, { desc = "Previous pinned file" })

vim.keymap.set("n", "<leader>vn", function()
	harpoon:list():next()
end, { desc = "Next pinned file" })
