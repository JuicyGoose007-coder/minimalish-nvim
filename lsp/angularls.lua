-- ngserver has to be told where TypeScript and Angular's language service
-- live. The project's own node_modules comes first, so it matches the
-- project's versions; the global install is the fallback.
local global = "/usr/lib/node_modules"

return {
	cmd = function(dispatchers, config)
		local root = config.root_dir or vim.fn.getcwd()
		local ts = { root .. "/node_modules", global }
		local ng = { root .. "/node_modules", global .. "/@angular/language-server/node_modules" }
		return vim.lsp.rpc.start({
			"ngserver",
			"--stdio",
			"--tsProbeLocations",
			table.concat(ts, ","),
			"--ngProbeLocations",
			table.concat(ng, ","),
		}, dispatchers)
	end,
	filetypes = { "typescript", "html", "htmlangular" },
	-- Only Angular projects; plain TypeScript and HTML keep ts_ls and html.
	root_markers = { "angular.json", "nx.json" },
	workspace_required = true,
}
