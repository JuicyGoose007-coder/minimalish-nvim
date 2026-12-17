require("nvim-treesitter").install({
	"lua",
	"vim",
	"vimdoc",
	"query",
	"comment",
	"bash",
	"zsh",
	"python",
	"go",
	"gomod",
	"rust",
	"c",
	"cpp",
	"java",
	"c_sharp",
	"toml",
	"json",
	"yaml",
	"markdown",
	"markdown_inline",
	"javascript",
	"typescript",
	"tsx",
	"html",
	"css",
	"vue",
	"angular",
	"php",
	"diff",
	"git_config",
})

local ie = "v:lua.require'nvim-treesitter'.indentexpr()"

-- No filetype list: get_filetypes is still missing nvim-treesitter's
-- aliases this early, so sh and typescriptreact would be dropped.
-- start() fails harmlessly when a filetype has no parser.
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
	callback = function(args)
		if pcall(vim.treesitter.start, args.buf) then
			vim.bo[args.buf].indentexpr = ie
		end
	end,
})
