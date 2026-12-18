-- Leader
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Core Nvim configuration
require("options")
require("ui")
require("autocmds")
require("keymaps")

-- Install
vim.api.nvim_create_autocmd("PackChanged", {
	group = vim.api.nvim_create_augroup("treesitter_update", { clear = true }),
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind

		if name == "nvim-treesitter" and kind ~= "delete" then
			-- On install this fires before the plugin is on rtp.
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			require("nvim-treesitter").update()
		end
	end,
})

local gh = function(x)
	return "https://github.com/" .. x
end

vim.pack.add({
	{ src = gh("rose-pine/nvim"), name = "rose-pine" },
	{
		src = gh("nvim-treesitter/nvim-treesitter"),
		version = "main",
	},
	gh("nvim-mini/mini.icons"),
	gh("nvim-mini/mini.pairs"),
	gh("nvim-mini/mini.hipatterns"),
	gh("windwp/nvim-ts-autotag"),
	gh("lewis6991/gitsigns.nvim"),
	gh("stevearc/conform.nvim"),
	{
		src = gh("Saghen/blink.cmp"),
		version = vim.version.range("1.*"),
	},
	gh("folke/sidekick.nvim"),
	gh("folke/which-key.nvim"),
	gh("folke/lazydev.nvim"),
	gh("folke/snacks.nvim"),
	-- Default mappings are <C-h/j/k/l>, which is what ~/.config/tmux/tmux.conf
	-- hands over when the pane's foreground command is nvim.
	gh("christoomey/vim-tmux-navigator"),
	gh("rachartier/tiny-cmdline.nvim"),
	gh("rachartier/tiny-inline-diagnostic.nvim"),
	gh("abecodes/tabout.nvim"),
	gh("kevinhwang91/nvim-hlslens"),
	gh("smnatale/remark.nvim"),
	gh("martindur/zdiff.nvim"),
	gh("sindrets/diffview.nvim"),
	gh("akinsho/bufferline.nvim"),
	gh("nvim-lualine/lualine.nvim"),
	gh("nvim-lua/plenary.nvim"),
	{
		src = gh("ThePrimeagen/harpoon"),
		version = "harpoon2",
	},
})

-- Plugins
require("colorscheme")
require("plugins.icons")
require("plugins.pairs")
require("plugins.treesitter")
require("plugins.autotag")
require("plugins.hipatterns")
require("plugins.sidekick")
require("plugins.gitsigns")
require("plugins.conform")
require("plugins.blink")
require("plugins.tiny-cmdline")
require("plugins.hlslens")
require("plugins.tabout")
require("plugins.whichkey")
require("plugins.lazydev")
require("plugins.snacks")
require("plugins.picker")
require("plugins.tiny-inline-diagnostic")
require("plugins.bufferline")
require("plugins.lualine")
require("plugins.remark")
require("plugins.zdiff")
require("plugins.diffview")
require("plugins.difftool")
require("plugins.harpoon")

-- Lsp
require("lsp")
