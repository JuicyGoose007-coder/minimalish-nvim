local M = {}

function M.open()
	-- The current file, so yazi starts with it selected
	local path = vim.api.nvim_buf_get_name(0)
	-- Yazi writes the picked paths here.
	local chooser = vim.fn.tempname()

	-- Scratch buffer that is wiped once hidden.
	local buf = vim.api.nvim_create_buf(false, true)
	vim.bo[buf].bufhidden = "wipe"

	local w = math.floor(vim.o.columns * 0.85)
	local h = math.floor(vim.o.lines * 0.8)
	local win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = w,
		height = h,
		col = math.floor((vim.o.columns - w) / 2),
		row = math.floor((vim.o.lines - h) / 2),
	})

	local cmd = { "yazi", "--chooser-file", chooser }
	if path ~= "" then
		table.insert(cmd, path)
	end

	vim.fn.jobstart(cmd, {
		term = true,
		on_exit = function()
			vim.api.nvim_win_close(win, true)
			if vim.fn.filereadable(chooser) == 0 then
				return
			end
			for _, f in ipairs(vim.fn.readfile(chooser)) do
				vim.cmd.edit(vim.fn.fnameescape(f))
			end
			vim.fn.delete(chooser)
		end,
	})
	vim.cmd.startinsert()
end

return M
