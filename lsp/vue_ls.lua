-- vue_ls handles the template and style parts of a .vue file. The script
-- part goes through ts_ls and its @vue/typescript-plugin (see ts_ls.lua),
-- so vue_ls sends its TypeScript questions as tsserver/request
-- notifications, and this handler passes them to ts_ls and back.
--
-- Notification handlers get no bufnr, so the right ts_ls is found from
-- the file named in the request. vue_ls waits on every request with no
-- timeout, so each one must get a tsserver/response, even an empty one.

local RETRIES, DELAY_MS = 20, 250 -- wait up to 5s for ts_ls to start

-- Most commands send { file = ... } or the file name first;
-- resolveAutoImportCompletionEntry nests it inside its completion data.
local function request_file(payload)
	if type(payload) ~= "table" then
		return nil
	end
	if type(payload.file) == "string" then
		return payload.file
	end
	local first = payload[1]
	if type(first) == "string" then
		return first
	end
	if type(first) == "table" and type(first.__vue__autoImportSuggestions) == "table" then
		return first.__vue__autoImportSuggestions.fileName
	end
end

-- The ts_ls attached to the file's buffer, else the one whose root holds
-- the file (deepest root wins). Returns the client and a buffer it owns.
local function ts_client_for(file)
	local buf = vim.fn.bufnr(file)
	if buf ~= -1 then
		local ts = vim.lsp.get_clients({ bufnr = buf, name = "ts_ls" })[1]
		if ts then
			return ts, buf
		end
	end
	local best
	for _, ts in ipairs(vim.lsp.get_clients({ name = "ts_ls" })) do
		if ts.root_dir and vim.fs.relpath(ts.root_dir, file) then
			if not best or #ts.root_dir > #best.root_dir then
				best = ts
			end
		end
	end
	if best then
		return best, next(best.attached_buffers)
	end
end

-- No file in the request: vue_ls runs one client per project, so the
-- ts_ls attached to one of its own buffers belongs to the same project.
local function ts_client_for_vue(client)
	for buf in pairs(client.attached_buffers) do
		local ts = vim.lsp.get_clients({ bufnr = buf, name = "ts_ls" })[1]
		if ts then
			return ts, buf
		end
	end
end

local function forward(client, id, command, payload, tries)
	-- vue_ls stopped while this request was waiting: nobody to answer.
	if client:is_stopped() then
		return
	end

	local file = request_file(payload)
	local ts, buf
	if file then
		ts, buf = ts_client_for(file)
	else
		ts, buf = ts_client_for_vue(client)
	end
	if not ts then
		if tries < RETRIES then
			vim.defer_fn(function()
				forward(client, id, command, payload, tries + 1)
			end, DELAY_MS)
		else
			-- Settle the request so vue_ls does not hang on this file.
			client:notify("tsserver/response", { { id, nil } })
		end
		return
	end

	ts:exec_cmd({
		title = "vue_request_forward",
		command = "typescript.tsserverRequest",
		arguments = { command, payload },
	}, { bufnr = buf }, function(_, response)
		client:notify("tsserver/response", { { id, response and response.body } })
	end)
end

return {
	cmd = { "vue-language-server", "--stdio" },
	filetypes = { "vue" },
	root_markers = { "package.json", ".git" },
	on_init = function(client)
		client.handlers["tsserver/request"] = function(_, result)
			local id, command, payload = unpack(result[1])
			forward(client, id, command, payload, 0)
		end
	end,
}
