local picker = Snacks.picker
local root = require("project").root

local map = function(lhs, fn, desc)
	vim.keymap.set("n", lhs, fn, { silent = true, desc = desc })
end

local at_root = function(pick)
	return function()
		pick({ cwd = root() })
	end
end

map("<leader>f", at_root(picker.files), "Find files")
map("<leader>g", at_root(picker.grep), "Live grep")
map("<leader>sb", picker.buffers, "Buffers")
map("<leader>sh", picker.help, "Help tags")
map("<leader>sd", picker.diagnostics_buffer, "Diagnostics")
map("<leader>ss", picker.lsp_symbols, "Symbols")
map("<leader>sk", picker.keymaps, "Keymaps")
map("<leader>sr", picker.recent, "Recent files")
-- Reads the loaded buffers themselves, so unsaved edits and unnamed
-- buffers are searched too; grep_buffers only greps the files on disk.
map("<leader>sl", function()
	picker.pick({
		title = "Lines in Open Buffers",
		format = "file",
		finder = function()
			local items = {}
			for _, buf in ipairs(vim.api.nvim_list_bufs()) do
				if vim.bo[buf].buflisted and vim.api.nvim_buf_is_loaded(buf) then
					local name = vim.api.nvim_buf_get_name(buf)
					local file = name ~= "" and name or "[No Name]"
					for lnum, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
						items[#items + 1] = {
							buf = buf,
							file = file,
							pos = { lnum, 0 },
							line = line,
							text = line,
						}
					end
				end
			end
			return items
		end,
	})
end, "Search open buffers")
map("<leader>z", picker.zoxide, "Jump to project")
map("<leader>sF", function()
	picker.files({ cwd = vim.uv.os_homedir() })
end, "Find files (home)")
map("<leader>sG", function()
	picker.grep({ cwd = vim.uv.os_homedir() })
end, "Live grep (home)")
map("<leader>/", picker.lines, "Search current file")
map("<leader>p", picker.registers, "Registers")

map("<leader>*", function()
	if vim.fn.expand("<cword>") == "" then
		vim.notify("No word under cursor", vim.log.levels.WARN)
		return
	end
	picker.grep_word({ cwd = root() })
end, "Grep word under cursor (project)")
