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
map("<leader>sl", picker.grep_buffers, "Search open buffers")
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
