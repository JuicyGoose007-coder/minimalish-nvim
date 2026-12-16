require("blink.cmp").setup({
	-- "default" keeps <C-y> to accept and <C-n>/<C-p> to navigate, which is
	-- what the native completion used
	keymap = {
		preset = "default",

		-- Takes the inline ghost text, like ^E in .zshrc.
		-- Works with the menu closed: select_and_accept is
		-- gated on is_visible(), which counts ghost text.
		["<C-e>"] = { "select_and_accept", "fallback" },
		["<CR>"] = { "select_and_accept", "fallback" },
		["<Right>"] = { "select_and_accept", "fallback" },
		["<C-g>"] = { "cancel", "fallback" },
		--

		-- Ask for an AI suggestion by hand
		["<A-y>"] = {
			function(cmp)
				cmp.show({ providers = { "minuet" } })
			end,
		},
	},

	appearance = { nerd_font_variant = "mono" },

	completion = {
		-- Don't hit the model every time insert mode starts
		trigger = { prefetch_on_insert = false },
		documentation = { auto_show = true, auto_show_delay_ms = 200 },
		menu = { border = "rounded" },
		-- zsh-autosuggestions-style inline preview.
		ghost_text = {
			enabled = true,
			show_with_selection = true,
			show_without_selection = true,
			show_without_menu = true,
		},
	},

	-- The menu opens on its own for : commands, but not for / and ? search.
	-- No preselect, so <CR> runs what was typed; arrows move the cursor.
	cmdline = {
		keymap = {
			preset = "cmdline",
			["<Right>"] = false,
			["<Left>"] = false,
		},
		completion = {
			list = { selection = { preselect = false } },
			menu = {
				auto_show = function()
					return vim.fn.getcmdtype() == ":"
				end,
			},
			ghost_text = { enabled = true },
		},
	},

	signature = { enabled = true, window = { border = "rounded" } },

	-- The multi-source merging that native completion could not do.
	sources = {
		default = { "lsp", "path", "snippets", "buffer", "minuet" },
		providers = {
			minuet = {
				name = "minuet",
				module = "minuet.blink",
				async = true, -- show LSP items now, merge the AI item when it arrives
				timeout_ms = 3000,
				score_offset = 50, -- puts the AI item at the top
			},
		},
	},

	fuzzy = { implementation = "prefer_rust_with_warning" },
})
