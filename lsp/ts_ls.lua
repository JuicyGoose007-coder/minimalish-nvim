return {
	cmd = { "typescript-language-server", "--stdio" },
	filetypes = {
		"javascript",
		"javascriptreact",
		"typescript",
		"typescriptreact",
		"vue",
	},
	root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" },
	-- Lets ts_ls understand the <script> part of .vue files; vue_ls.lua
	-- forwards its requests here. The path is a stable symlink inside
	-- Arch's vue-language-server package.
	init_options = {
		plugins = {
			{
				name = "@vue/typescript-plugin",
				location = "/usr/lib/node_modules/@vue/language-server/node_modules/@vue/typescript-plugin",
				languages = { "vue" },
			},
		},
	},
}
