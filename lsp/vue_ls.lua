-- vue_ls handles the template and style parts of a .vue file. The script
-- part goes through ts_ls and its @vue/typescript-plugin (see ts_ls.lua),
-- so vue_ls sends its TypeScript questions as tsserver/request
-- notifications, and this handler passes them to ts_ls and back.
return {
	cmd = { "vue-language-server", "--stdio" },
	filetypes = { "vue" },
	root_markers = { "package.json", ".git" },
	on_init = function(client)
		client.handlers["tsserver/request"] = function(_, result, context)
			local ts = vim.lsp.get_clients({ bufnr = context.bufnr, name = "ts_ls" })[1]
			if not ts then
				vim.notify("vue_ls: ts_ls is not attached to this buffer", vim.log.levels.ERROR)
				return
			end

			local id, command, payload = unpack(result[1])
			ts:exec_cmd({
				title = "vue_request_forward",
				command = "typescript.tsserverRequest",
				arguments = { command, payload },
			}, { bufnr = context.bufnr }, function(_, response)
				client:notify("tsserver/response", { { id, response and response.body } })
			end)
		end
	end,
}
