require("sidekick").setup({
	nes = { enabled = false },
	cli = { mux = { enabled = true } },
})

local cli = require("sidekick.cli")
vim.keymap.set("n", "<leader>aa", function()
	cli.toggle()
end, { desc = "Toggle AI CLI" })
vim.keymap.set("n", "<leader>as", function()
	cli.select()
end, { desc = "Select AI CLI" })
vim.keymap.set("n", "<leader>at", function()
	cli.send({ msg = "{this}" })
end, { desc = "Send this to AI CLI" })
vim.keymap.set("n", "<leader>af", function()
	cli.send({ msg = "{file}" })
end, { desc = "Send file to AI CLI" })
vim.keymap.set("x", "<leader>av", function()
	cli.send({ msg = "{selection}" })
end, { desc = "Send selection to AI CLI" })
vim.keymap.set("n", "<leader>ap", function()
	cli.prompt()
end, { desc = "Choose AI prompt" })
