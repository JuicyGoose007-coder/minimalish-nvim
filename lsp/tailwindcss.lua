-- workspace_required: only start inside a project, not on every loose
-- HTML or CSS file. The server itself stays idle unless Tailwind is
-- installed in that project.
return {
	cmd = { "tailwindcss-language-server", "--stdio" },
	filetypes = {
		"html",
		"htmlangular",
		"css",
		"scss",
		"javascriptreact",
		"typescriptreact",
		"vue",
		"php",
	},
	root_markers = {
		"tailwind.config.js",
		"tailwind.config.cjs",
		"tailwind.config.mjs",
		"tailwind.config.ts",
		"postcss.config.js",
		"postcss.config.cjs",
		"postcss.config.mjs",
		"package.json",
		".git",
	},
	workspace_required = true,
	settings = {
		tailwindCSS = {
			-- Neovim sends the filetype as the language; Tailwind only
			-- knows Angular templates as plain HTML.
			includeLanguages = { htmlangular = "html" },
		},
	},
}
