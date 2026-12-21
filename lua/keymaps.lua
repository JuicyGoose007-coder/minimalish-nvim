-- Write and quit
vim.keymap.set("n", "<leader>w", "<cmd>w<cr>", { silent = true, desc = "Write" })
vim.keymap.set("n", "<C-s>", "<cmd>w<cr>", { silent = true, desc = "Write" })
vim.keymap.set("n", "<leader>q", "<cmd>q<cr>", { silent = true, desc = "Quit" })
vim.keymap.set("n", "<C-q>", "<cmd>q<cr>", { silent = true, desc = "Quit" })

-- Redo
vim.keymap.set("n", "U", "<c-r>", { silent = true, desc = "Redo" })

-- Restart
vim.keymap.set("n", "<leader>R", "<cmd>restart<cr>", { silent = true, desc = "Restart" })

-- Pack update
vim.keymap.set("n", "<leader>u", function()
	vim.pack.update()
end, { silent = true, desc = "Update Packages" })

-- Browse undo history, including branches.
vim.cmd.packadd("nvim.undotree")
vim.keymap.set("n", "<leader>U", "<cmd>Undotree<cr>", { silent = true, desc = "Undo tree" })

vim.keymap.set("n", "<leader>xx", function()
	vim.diagnostic.setqflist()
end, { desc = "Diagnostics (quickfix)" })
vim.keymap.set("n", "<leader>xX", function()
	vim.diagnostic.setloclist()
end, { desc = "Diagnostics (location list)" })
vim.keymap.set("n", "<leader>xq", "<cmd>copen<cr>", { desc = "Quickfix list" })
vim.keymap.set("n", "<leader>xl", "<cmd>lopen<cr>", { desc = "Location list" })

-- vim.ui.open returns (cmd, err): the handler is only known to have
-- worked once it exits 0, so wait on it like Nvim's own gx does.
local function open_uri(uri)
	local cmd, err = vim.ui.open(uri)
	local rv = cmd and cmd:wait(1000) or nil
	if cmd and rv and rv.code ~= 0 then
		err = ("vim.ui.open: command %s (%d): %s"):format(
			rv.code == 124 and "timeout" or "failed",
			rv.code,
			vim.inspect(cmd.cmd)
		)
	end
	return err
end

-- Web pages go to Chrome rather than the system default (Firefox).
-- Not waited on like open_uri: a cold-started Chrome keeps running, and
-- wait() would time out and kill it.
local chrome = vim.fn.exepath("google-chrome-stable")
if chrome == "" then
	chrome = vim.fn.exepath("google-chrome")
end

local function open_in_chrome(uri)
	if chrome == "" then
		return open_uri(uri)
	end
	local ok, err = pcall(vim.system, { chrome, uri }, { detach = true })
	return not ok and err or nil
end

-- Nvim's gx falls back to the filename under the cursor and hands it to
-- xdg-open, which has no handler here and forks a headless nvim that
-- never exits. Local paths open in this editor instead.
vim.keymap.set("n", "gx", function()
	for _, target in ipairs(require("vim.ui")._get_urls()) do
		if target:match("^%a[%w+.-]*:") then
			-- Not `a and b or c`: open_in_chrome returns nil on success,
			-- which would fall through and open the URL a second time.
			local err
			if target:match("^https?:") then
				err = open_in_chrome(target)
			else
				err = open_uri(target)
			end
			if err then
				vim.notify(err, vim.log.levels.ERROR)
			end
		elseif target ~= "" then
			local path = vim.fn.fnamemodify(target, ":p")
			if vim.uv.fs_stat(path) then
				vim.cmd.edit(vim.fn.fnameescape(path))
			else
				vim.notify("No such file: " .. target, vim.log.levels.WARN)
			end
		end
	end
end, { silent = true, desc = "Open URL, or file under cursor" })

-- Preview the current file (an HTML page, say) in Chrome.
vim.keymap.set("n", "<leader>o", function()
	local path = vim.api.nvim_buf_get_name(0)
	if path == "" or not vim.uv.fs_stat(path) then
		vim.notify("Buffer has no file on disk", vim.log.levels.WARN)
		return
	end
	if vim.bo.modified then
		vim.cmd.write()
	end
	local err = open_in_chrome(vim.uri_from_fname(path))
	if err then
		vim.notify(err, vim.log.levels.ERROR)
	end
end, { silent = true, desc = "Open file in Chrome" })

-- Deletes feed the system clipboard now that clipboard=unnamedplus,
-- so keep an explicit way to throw text away instead.
vim.keymap.set({ "n", "v" }, "<leader>D", '"_d', { desc = "Delete to void" })

-- Visual P already leaves the registers alone (:h v_P), and unlike the
-- usual "_dP it also gets the last line right.
vim.keymap.set("x", "p", "P", { desc = "Paste without yanking" })

-- Keep the cursor and the selection where they were.
vim.keymap.set("n", "J", "mzJ`z", { silent = true, desc = "Join lines" })
vim.keymap.set("x", "<", "<gv", { silent = true })
vim.keymap.set("x", ">", ">gv", { silent = true })

-- Centre the viewport on big jumps.
vim.keymap.set("n", "<C-d>", "<C-d>zz", { silent = true })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { silent = true })

-- A count still means real lines; a bare j/k walks the wrapped line.
vim.keymap.set({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
vim.keymap.set({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

vim.keymap.set("n", "<Esc>", function()
	vim.cmd.nohlsearch()
	vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1)
end, { silent = true, desc = "Clear search highlight and multicursors" })

-- Move lines.
vim.keymap.set("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { silent = true, desc = "Move line down" })
vim.keymap.set("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { silent = true, desc = "Move line up" })
vim.keymap.set(
	"v",
	"<A-j>",
	":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv",
	{ silent = true, desc = "Move selection down" }
)
vim.keymap.set(
	"v",
	"<A-k>",
	":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv",
	{ silent = true, desc = "Move selection up" }
)

-- Alternate buffer
vim.keymap.set("n", "<leader>bb", "<cmd>buffer #<cr>", { silent = true, desc = "Last buffer" })
vim.keymap.set("n", "<S-l>", "<cmd>bnext<cr>", { silent = true, desc = "Next buffer" })
vim.keymap.set("n", "<S-h>", "<cmd>bprevious<cr>", { silent = true, desc = "Prev buffer" })

-- Close buffers
vim.keymap.set("n", "<leader>bd", function()
	Snacks.bufdelete()
end, { desc = "Delete buffer" })
vim.keymap.set("n", "<leader>bo", function()
	Snacks.bufdelete.other()
end, { desc = "Delete other buffer" })

-- Leave the command line open for editing. In Visual mode, ":" supplies '<,'>.
vim.keymap.set("n", "<leader>rs", ":%s///gI<Left><Left><Left><Left>", { desc = "Substitute in buffer" })
vim.keymap.set("x", "<leader>rs", ":s///gI<Left><Left><Left><Left>", { desc = "Substitute on selected lines" })

-- CTRL-R CTRL-W fills in the word under the cursor. Start in the replacement field.
vim.keymap.set("n", "<leader>rw", ":%s/\\<<C-r><C-w>\\>//gI<Left><Left><Left>", {
	desc = "Replace word under cursor",
})

-- Splits
vim.keymap.set("n", "<leader>|b", ":split ", { desc = "Split buffer" })
vim.keymap.set("n", "<leader>|v", ":vsplit ", { desc = "VSplit buffer" })

-- Yazi no plugin
vim.keymap.set("n", "<leader>y", function()
	require("yazi").open()
end, { desc = "Yazi" })

-- Spell check
vim.keymap.set("n", "<leader>S", function()
	vim.wo.spell = not vim.wo.spell
	vim.notify("Spell " .. (vim.wo.spell and "on" or "off"))
end, { desc = "Toggle spell" })
