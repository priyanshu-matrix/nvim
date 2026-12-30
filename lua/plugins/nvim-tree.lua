return {
	"nvim-tree/nvim-tree.lua",
	version = "*",
	lazy = false,
	dependencies = {
		"nvim-tree/nvim-web-devicons",
	},
	keys = {
		{ "<leader>e", "<cmd>NvimTreeToggle<CR>", desc = "Toggle NvimTree" },
	},
	config = function()
		require("nvim-web-devicons").setup()
		require("nvim-tree").setup({
			hijack_netrw = true,
			sort = {
				sorter = "case_sensitive",
			},
			view = {
				width = 30,
				side = "left",
			},
			renderer = {
				group_empty = true,
				root_folder_label = function(path)
					return "◢◤ GEOFRONT // " .. vim.fn.fnamemodify(path, ":t"):upper()
				end,
				indent_markers = {
					enable = true,
					inline_arrows = true,
					icons = {
						corner = "┗",
						edge = "┃",
						item = "┣",
						bottom = "━",
						none = " ",
					},
				},
				icons = {
					show = {
						file = true,
						folder = true,
						folder_arrow = true,
						git = true,
					},
				},
			},
			filters = {
				dotfiles = false,
				git_ignored = false,
			},
		})
	end,
}
