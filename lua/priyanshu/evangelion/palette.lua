local M = {}

M.palettes = {
	unit01 = {
		name = "evangelion",
		unit_tag = "EVA-01",
		unit_full = "EVA-01 // TEST TYPE",
		bg = "#07060d",
		bg_dark = "#040308",
		bg_float = "#0c0a16",
		bg_highlight = "#161128",
		bg_visual = "#2e1a47",
		bg_panel = "#120e21",
		border = "#ff8800",
		border_alt = "#7b2cbf",
		fg = "#e8e3f5",
		fg_dim = "#9e97b8",
		comment = "#685f88",
		purple = "#b565f7",
		purple_deep = "#5a189a",
		green = "#39ff14",
		green_soft = "#52ffa8",
		orange = "#ff9800",
		orange_deep = "#ff5500",
		yellow = "#ffd60a",
		cyan = "#00e5ff",
		red = "#ff1e42",
		magenta = "#ff2a85",
		cursor = "#39ff14",
	},
	magi = {
		name = "evangelion-magi",
		unit_tag = "MAGI",
		unit_full = "MAGI // SYS-6008",
		bg = "#050505",
		bg_dark = "#020202",
		bg_float = "#0b0906",
		bg_highlight = "#171108",
		bg_visual = "#332007",
		bg_panel = "#120d06",
		border = "#ff9830",
		border_alt = "#50ff50",
		fg = "#f4ead5",
		fg_dim = "#b09e80",
		comment = "#70624a",
		purple = "#ff7700",
		purple_deep = "#5c2800",
		green = "#50ff50",
		green_soft = "#7dffb3",
		orange = "#ff9830",
		orange_deep = "#ff5500",
		yellow = "#ffe033",
		cyan = "#00e5ff",
		red = "#ff2222",
		magenta = "#ff5c8a",
		cursor = "#ff9830",
	},
	unit02 = {
		name = "evangelion-unit02",
		unit_tag = "EVA-02",
		unit_full = "EVA-02 // PROD MODEL",
		bg = "#0a0507",
		bg_dark = "#050203",
		bg_float = "#13080b",
		bg_highlight = "#210d12",
		bg_visual = "#3d121c",
		bg_panel = "#18090d",
		border = "#ff2e38",
		border_alt = "#ff9800",
		fg = "#f7e6e6",
		fg_dim = "#b8969a",
		comment = "#78555a",
		purple = "#ff2e38",
		purple_deep = "#590d16",
		green = "#39ff88",
		green_soft = "#ffc300",
		orange = "#ff8800",
		orange_deep = "#ff5400",
		yellow = "#ffe135",
		cyan = "#00f0ff",
		red = "#ff0044",
		magenta = "#ff4d94",
		cursor = "#ff2e38",
	},
}

M.map_scheme_to_variant = {
	["evangelion"] = "unit01",
	["unit01"] = "unit01",
	["evangelion-magi"] = "magi",
	["magi"] = "magi",
	["evangelion-unit02"] = "unit02",
	["unit02"] = "unit02",
}

function M.get(name)
	local key = name and M.map_scheme_to_variant[name] or "unit01"
	return M.palettes[key] or M.palettes.unit01
end

function M.is_evangelion(name)
	return name ~= nil and M.map_scheme_to_variant[name] ~= nil
end

return M
