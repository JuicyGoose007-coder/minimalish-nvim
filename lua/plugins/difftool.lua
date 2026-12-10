-- Native side-by-side diffs that need no git: unsaved edits vs disk, file
-- vs file, buffer vs clipboard, and directories (Nvim 0.12's :DiffTool).
-- The reference always opens on the left, your buffer stays on the right.
vim.cmd.packadd("nvim.difftool")

local map = function(lhs, rhs, desc)
	vim.keymap.set("n", lhs, rhs, { silent = true, desc = desc })
end

-- Open `lines` in a read-only scratch pane left of the current window and
-- diff the two. `q` in the scratch pane ends the diff.
local function diff_against(lines, name)
	local ft = vim.bo.filetype
	vim.cmd.diffthis()
	vim.cmd("vertical leftabove new")
	local buf = vim.api.nvim_get_current_buf()
	vim.bo[buf].buftype = "nofile"
	vim.bo[buf].bufhidden = "wipe"
	vim.bo[buf].swapfile = false
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
	vim.bo[buf].modifiable = false
	vim.bo[buf].filetype = ft
	vim.b[buf].diff_scratch = true
	pcall(vim.api.nvim_buf_set_name, buf, name)
	vim.cmd.diffthis()
	vim.keymap.set("n", "q", "<Cmd>DiffClose<CR>", { buffer = buf, desc = "Close diff" })
	vim.cmd.wincmd("p")
end

-- Turn diff off in this tab and close the scratch panes opened above.
vim.api.nvim_create_user_command("DiffClose", function()
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if vim.b[vim.api.nvim_win_get_buf(win)].diff_scratch then
			vim.api.nvim_win_close(win, true)
		end
	end
	vim.cmd("diffoff!")
end, { desc = "Close the diff in this tab" })

-- Classic :DiffOrig: what changed since the last :w.
vim.api.nvim_create_user_command("DiffOrig", function()
	local file = vim.api.nvim_buf_get_name(0)
	if vim.fn.filereadable(file) == 0 then
		vim.notify("Buffer has no file on disk", vim.log.levels.WARN)
		return
	end
	diff_against(vim.fn.readfile(file), "disk://" .. vim.fn.fnamemodify(file, ":t"))
end, { desc = "Diff unsaved changes against the file on disk" })

map("<leader>do", "<Cmd>DiffOrig<CR>", "Unsaved changes vs disk")

map("<leader>dc", function()
	diff_against(vim.split(vim.fn.getreg("+"), "\n", { plain = true }), "clipboard://")
end, "Compare with clipboard")

map("<leader>df", function()
	Snacks.picker.files({
		-- Search from the project's parent so sibling folders are in reach.
		cwd = vim.fs.dirname(require("project").root()),
		title = "Compare with file",
		confirm = function(picker, item)
			picker:close()
			if item then
				vim.cmd("vertical leftabove diffsplit " .. vim.fn.fnameescape(Snacks.picker.util.path(item)))
				vim.cmd.wincmd("p")
			end
		end,
	})
end, "Compare with file")

-- Mark any two windows with this to diff them (e.g. two open buffers).
map("<leader>dw", function()
	vim.cmd(vim.wo.diff and "diffoff" or "diffthis")
end, "Toggle diff for window")

map("<leader>dq", "<Cmd>DiffClose<CR>", "Close diff")

-- Directories (or two arbitrary paths): fill in the two paths and press Enter.
vim.keymap.set("n", "<leader>dd", ":DiffTool ", { desc = "Compare two paths (DiffTool)" })
