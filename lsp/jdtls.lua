vim.api.nvim_create_autocmd("BufReadCmd", {
	group = vim.api.nvim_create_augroup("jdtls_class_files", { clear = true }),
	pattern = "jdt://*",
	desc = "Read Java class source from jdtls",
	callback = function(args)
		local buf = args.buf
		local client = vim.lsp.get_clients({ name = "jdtls", bufnr = vim.fn.bufnr("#") })[1]
			or vim.lsp.get_clients({ name = "jdtls" })[1]
		if not client then
			error("Open a Java project with jdtls before reading a class file")
		end

		-- Definition jumps need the source lines before they place the cursor.
		local reply, err = client:request_sync("java/classFileContents", { uri = args.match }, 5000, buf)
		if not reply or reply.err or type(reply.result) ~= "string" then
			error(
				"Could not read Java class source: "
					.. (err or (reply and reply.err and reply.err.message) or args.match)
			)
		end

		local lines = vim.split(reply.result:gsub("\r\n", "\n"):gsub("\n$", ""), "\n", { plain = true })
		local options = vim.bo[buf]
		options.buftype = "nofile"
		options.swapfile = false
		options.modifiable = true
		vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
		options.modified = false
		options.modifiable = false
		options.readonly = true
		options.filetype = "java"
		vim.lsp.buf_attach_client(buf, client.id)
	end,
})

-- jdtls keeps an index per project in its -data dir; sharing one dir
-- across projects corrupts it, so derive the dir from the root.
return {
	cmd = function(dispatchers, config)
		local root = config.root_dir or vim.fn.getcwd()
		local data = vim.fn.stdpath("cache") .. "/jdtls/" .. root:gsub("/", "_")
		return vim.lsp.rpc.start({ "jdtls", "-data", data }, dispatchers)
	end,
	filetypes = { "java" },
	root_markers = { "pom.xml", "build.gradle", "build.gradle.kts", "settings.gradle", ".git" },
	init_options = {
		extendedClientCapabilities = { classFileContentsSupport = true },
	},
}
