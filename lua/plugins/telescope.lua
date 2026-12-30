return {
	"nvim-telescope/telescope.nvim",
	version = "*",
	dependencies = {
		"nvim-lua/plenary.nvim",
		-- optional but recommended
		{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
	},
	config = function()
		local telescope = require("telescope")
		telescope.setup({
			defaults = {
				prompt_prefix = " ◢◤ MAGI > ",
				selection_caret = " ▸ ",
				entry_prefix = "   ",
				borderchars = { "━", "┃", "━", "┃", "┏", "┓", "┛", "┗" },
				prompt_title = " ◢◤ MAGI // TARGET QUERY ◢◤ ",
				results_title = " ◢◤ GEOFRONT ARCHIVES ◢◤ ",
				preview_title = " ◢◤ VISUAL TELEMETRY ◢◤ ",
			},
		})
		pcall(telescope.load_extension, "fzf")
	end,
}
