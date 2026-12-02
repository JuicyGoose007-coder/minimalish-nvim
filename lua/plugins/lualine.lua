require("lualine").setup({
	options = {
		theme = "auto",
		globalstatus = true,
	},
	sections = {
		lualine_x = {
			{ "%S", padding = 0 },
			function()
				local register = vim.fn.reg_recording()
				return register == "" and "" or "recording @" .. register
			end,
			"encoding",
			"fileformat",
			"filetype",
		},
	},
})
