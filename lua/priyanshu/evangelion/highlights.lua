local palette = require("priyanshu.evangelion.palette")

local M = {}

local function set_hl(group, opts)
	vim.api.nvim_set_hl(0, group, opts)
end

function M.apply_hud_groups(p)
	p = p or palette.palettes.unit01

	set_hl("NervHazard", { fg = p.orange_deep, bold = true })
	set_hl("NervHazardBanner", { fg = p.bg_dark, bg = p.orange, bold = true })
	set_hl("NervEmergencyBanner", { fg = "#ffffff", bg = p.red, bold = true })
	set_hl("NervGreenBanner", { fg = p.bg_dark, bg = p.green, bold = true })
	set_hl("NervPurpleBanner", { fg = "#ffffff", bg = p.purple_deep, bold = true })
	set_hl("NervCyanBanner", { fg = p.bg_dark, bg = p.cyan, bold = true })
	set_hl("NervOrange", { fg = p.orange, bold = true })
	set_hl("NervAmberDim", { fg = p.fg_dim })
	set_hl("NervGreen", { fg = p.green, bold = true })
	set_hl("NervRed", { fg = p.red, bold = true })
	set_hl("NervPurple", { fg = p.purple, bold = true })
	set_hl("NervCyan", { fg = p.cyan, bold = true })
	set_hl("NervYellow", { fg = p.yellow, bold = true })
	set_hl("NervBoxBorder", { fg = p.border })
	set_hl("NervMagiBox", { fg = p.cyan, bold = true })
	set_hl("NervStatusBg", { fg = p.fg, bg = p.bg_dark })
	set_hl("NervStatusSection", { fg = p.fg_dim, bg = p.bg_panel })
	set_hl("NervWinbarBg", { fg = p.fg_dim, bg = p.bg_panel })
end

function M.apply(variant, scheme_name)
	local p = palette.palettes[variant] or palette.palettes.unit01
	scheme_name = scheme_name or p.name

	vim.cmd("hi clear")
	if vim.fn.exists("syntax_on") == 1 then
		vim.cmd("syntax reset")
	end

	vim.o.termguicolors = true
	vim.o.background = "dark"
	vim.g.colors_name = scheme_name

	-- Terminal ANSI 16-color NERV phosphor palette
	vim.g.terminal_color_0 = p.bg_dark
	vim.g.terminal_color_1 = p.red
	vim.g.terminal_color_2 = p.green
	vim.g.terminal_color_3 = p.yellow
	vim.g.terminal_color_4 = p.purple_deep
	vim.g.terminal_color_5 = p.magenta
	vim.g.terminal_color_6 = p.cyan
	vim.g.terminal_color_7 = p.fg_dim
	vim.g.terminal_color_8 = p.comment
	vim.g.terminal_color_9 = p.orange_deep
	vim.g.terminal_color_10 = p.green_soft
	vim.g.terminal_color_11 = p.orange
	vim.g.terminal_color_12 = p.purple
	vim.g.terminal_color_13 = p.magenta
	vim.g.terminal_color_14 = p.cyan
	vim.g.terminal_color_15 = p.fg

	local groups = {
		-- Editor UI
		Normal = { fg = p.fg, bg = p.bg },
		NormalNC = { fg = p.fg_dim, bg = p.bg },
		NormalFloat = { fg = p.fg, bg = p.bg_float },
		FloatBorder = { fg = p.border, bg = p.bg_float },
		FloatTitle = { fg = p.bg_dark, bg = p.orange, bold = true },
		FloatFooter = { fg = p.green, bg = p.bg_float, bold = true },
		Cursor = { fg = p.bg_dark, bg = p.cursor },
		TermCursor = { fg = p.bg_dark, bg = p.cursor },
		CursorLine = { bg = p.bg_highlight },
		CursorColumn = { bg = p.bg_highlight },
		ColorColumn = { bg = p.bg_panel },
		LineNr = { fg = p.comment },
		CursorLineNr = { fg = p.orange, bold = true },
		SignColumn = { fg = p.fg_dim, bg = "NONE" },
		WinSeparator = { fg = p.comment },
		VertSplit = { fg = p.comment },
		Folded = { fg = p.orange, bg = p.bg_panel },
		FoldColumn = { fg = p.comment, bg = "NONE" },
		EndOfBuffer = { fg = p.bg_highlight },
		Visual = { bg = p.bg_visual },
		Search = { fg = p.bg_dark, bg = p.yellow, bold = true },
		IncSearch = { fg = p.bg_dark, bg = p.orange, bold = true },
		CurSearch = { fg = p.bg_dark, bg = p.green, bold = true },
		MatchParen = { fg = p.cyan, bg = p.bg_visual, bold = true, underline = true },
		Pmenu = { fg = p.fg, bg = p.bg_float },
		PmenuSel = { fg = p.bg_dark, bg = p.orange, bold = true },
		PmenuSbar = { bg = p.bg_panel },
		PmenuThumb = { bg = p.purple },
		Directory = { fg = p.orange, bold = true },
		Title = { fg = p.orange, bold = true },
		ErrorMsg = { fg = p.red, bold = true },
		WarningMsg = { fg = p.yellow, bold = true },
		MoreMsg = { fg = p.green, bold = true },
		Question = { fg = p.cyan, bold = true },
		NonText = { fg = p.comment },
		SpecialKey = { fg = p.purple },
		StatusLine = { fg = p.fg, bg = p.bg_dark },
		StatusLineNC = { fg = p.comment, bg = p.bg_dark },
		WinBar = { fg = p.fg_dim, bg = p.bg_panel },
		WinBarNC = { fg = p.comment, bg = p.bg_dark },
		TabLine = { fg = p.fg_dim, bg = p.bg_dark },
		TabLineFill = { bg = p.bg_dark },
		TabLineSel = { fg = p.bg_dark, bg = p.orange, bold = true },

		-- Standard Syntax
		Comment = { fg = p.comment, italic = true },
		Constant = { fg = p.orange_deep },
		String = { fg = p.green },
		Character = { fg = p.green },
		Number = { fg = p.yellow },
		Boolean = { fg = p.yellow, bold = true },
		Float = { fg = p.yellow },
		Identifier = { fg = p.fg },
		Function = { fg = p.green_soft, bold = true },
		Statement = { fg = p.purple, bold = true },
		Conditional = { fg = p.purple, bold = true },
		Repeat = { fg = p.purple, bold = true },
		Label = { fg = p.orange },
		Operator = { fg = p.cyan },
		Keyword = { fg = p.purple, bold = true },
		Exception = { fg = p.red, bold = true },
		PreProc = { fg = p.orange_deep, bold = true },
		Include = { fg = p.orange_deep, bold = true },
		Define = { fg = p.orange_deep, bold = true },
		Macro = { fg = p.orange_deep, bold = true },
		Type = { fg = p.orange, bold = true },
		StorageClass = { fg = p.purple },
		Structure = { fg = p.orange, bold = true },
		Typedef = { fg = p.orange },
		Special = { fg = p.magenta },
		Delimiter = { fg = p.fg_dim },
		Underlined = { fg = p.cyan, underline = true },
		Error = { fg = p.red, bold = true },
		Todo = { fg = p.bg_dark, bg = p.yellow, bold = true },
		Added = { fg = p.green },
		Changed = { fg = p.orange },
		Removed = { fg = p.red },

		-- Treesitter
		["@variable"] = { fg = p.fg },
		["@variable.builtin"] = { fg = p.magenta, italic = true },
		["@variable.parameter"] = { fg = p.fg_dim, italic = true },
		["@variable.member"] = { fg = p.cyan },
		["@property"] = { fg = p.cyan },
		["@constant"] = { fg = p.orange_deep, bold = true },
		["@constant.builtin"] = { fg = p.yellow, bold = true },
		["@constant.macro"] = { fg = p.orange_deep, bold = true },
		["@module"] = { fg = p.cyan },
		["@namespace"] = { fg = p.cyan },
		["@string"] = { fg = p.green },
		["@string.escape"] = { fg = p.magenta, bold = true },
		["@string.regexp"] = { fg = p.orange },
		["@number"] = { fg = p.yellow },
		["@boolean"] = { fg = p.yellow, bold = true },
		["@function"] = { fg = p.green_soft, bold = true },
		["@function.call"] = { fg = p.green_soft },
		["@function.method"] = { fg = p.green_soft },
		["@function.method.call"] = { fg = p.green_soft },
		["@function.builtin"] = { fg = p.cyan, bold = true },
		["@constructor"] = { fg = p.orange, bold = true },
		["@operator"] = { fg = p.cyan },
		["@keyword"] = { fg = p.purple, bold = true },
		["@keyword.function"] = { fg = p.purple, bold = true },
		["@keyword.return"] = { fg = p.red, bold = true },
		["@keyword.conditional"] = { fg = p.purple, bold = true },
		["@keyword.repeat"] = { fg = p.purple, bold = true },
		["@keyword.operator"] = { fg = p.purple, bold = true },
		["@keyword.import"] = { fg = p.orange_deep, bold = true },
		["@keyword.directive"] = { fg = p.orange_deep, bold = true },
		["@type"] = { fg = p.orange, bold = true },
		["@type.builtin"] = { fg = p.orange },
		["@type.qualifier"] = { fg = p.purple },
		["@punctuation.bracket"] = { fg = p.fg_dim },
		["@punctuation.delimiter"] = { fg = p.fg_dim },
		["@comment"] = { fg = p.comment, italic = true },
		["@comment.documentation"] = { fg = p.fg_dim, italic = true },
		["@comment.todo"] = { fg = p.bg_dark, bg = p.yellow, bold = true },
		["@comment.error"] = { fg = p.bg_dark, bg = p.red, bold = true },
		["@comment.warning"] = { fg = p.bg_dark, bg = p.orange, bold = true },
		["@comment.note"] = { fg = p.bg_dark, bg = p.cyan, bold = true },

		-- LSP Semantic Tokens
		["@lsp.type.class"] = { link = "@type" },
		["@lsp.type.struct"] = { link = "@type" },
		["@lsp.type.enum"] = { link = "@type" },
		["@lsp.type.type"] = { link = "@type" },
		["@lsp.type.enumMember"] = { link = "@constant" },
		["@lsp.type.function"] = { link = "@function" },
		["@lsp.type.method"] = { link = "@function" },
		["@lsp.type.macro"] = { link = "@constant.macro" },
		["@lsp.type.namespace"] = { link = "@module" },
		["@lsp.type.parameter"] = { link = "@variable.parameter" },
		["@lsp.type.property"] = { link = "@property" },
		["@lsp.type.variable"] = {},

		-- Diagnostics
		DiagnosticError = { fg = p.red },
		DiagnosticWarn = { fg = p.yellow },
		DiagnosticInfo = { fg = p.cyan },
		DiagnosticHint = { fg = p.green_soft },
		DiagnosticVirtualTextError = { fg = p.red, bg = "#22060d", bold = true },
		DiagnosticVirtualTextWarn = { fg = p.yellow, bg = "#221704" },
		DiagnosticVirtualTextInfo = { fg = p.cyan, bg = "#051b24" },
		DiagnosticVirtualTextHint = { fg = p.green_soft, bg = "#061f14" },
		DiagnosticUnderlineError = { undercurl = true, sp = p.red },
		DiagnosticUnderlineWarn = { undercurl = true, sp = p.yellow },
		DiagnosticUnderlineInfo = { undercurl = true, sp = p.cyan },
		DiagnosticUnderlineHint = { undercurl = true, sp = p.green_soft },

		-- Telescope
		TelescopeNormal = { fg = p.fg, bg = p.bg_float },
		TelescopeBorder = { fg = p.border, bg = p.bg_float },
		TelescopePromptNormal = { fg = p.fg, bg = p.bg_panel },
		TelescopePromptBorder = { fg = p.green, bg = p.bg_panel },
		TelescopePromptPrefix = { fg = p.orange, bold = true },
		TelescopePromptTitle = { fg = p.bg_dark, bg = p.green, bold = true },
		TelescopeResultsTitle = { fg = p.bg_dark, bg = p.orange, bold = true },
		TelescopePreviewTitle = { fg = "#ffffff", bg = p.purple_deep, bold = true },
		TelescopeSelection = { fg = p.green, bg = p.bg_highlight, bold = true },
		TelescopeSelectionCaret = { fg = p.orange, bg = p.bg_highlight, bold = true },
		TelescopeMatching = { fg = p.yellow, bold = true },

		-- NvimTree
		NvimTreeNormal = { fg = p.fg, bg = p.bg_dark },
		NvimTreeNormalNC = { fg = p.fg_dim, bg = p.bg_dark },
		NvimTreeRootFolder = { fg = p.orange, bold = true },
		NvimTreeFolderName = { fg = p.fg },
		NvimTreeOpenedFolderName = { fg = p.green, bold = true },
		NvimTreeEmptyFolderName = { fg = p.comment },
		NvimTreeFolderIcon = { fg = p.orange },
		NvimTreeIndentMarker = { fg = p.border_alt },
		NvimTreeWinSeparator = { fg = p.border, bg = p.bg_dark },
		NvimTreeGitDirty = { fg = p.orange },
		NvimTreeGitNew = { fg = p.green },
		NvimTreeGitDeleted = { fg = p.red },
		NvimTreeSpecialFile = { fg = p.yellow, underline = true },

		-- nvim-cmp
		CmpItemAbbr = { fg = p.fg },
		CmpItemAbbrDeprecated = { fg = p.comment, strikethrough = true },
		CmpItemAbbrMatch = { fg = p.green, bold = true },
		CmpItemAbbrMatchFuzzy = { fg = p.yellow, bold = true },
		CmpItemMenu = { fg = p.orange },
		CmpItemKindFunction = { fg = p.green_soft },
		CmpItemKindMethod = { fg = p.green_soft },
		CmpItemKindVariable = { fg = p.cyan },
		CmpItemKindKeyword = { fg = p.purple },
		CmpItemKindClass = { fg = p.orange },
		CmpItemKindStruct = { fg = p.orange },
		CmpItemKindSnippet = { fg = p.yellow },

		-- DAP & CompetiTest
		DapBreakpoint = { fg = p.red },
		DapStopped = { fg = p.green },
		CompetiTestRunning = { fg = p.orange, bold = true },
		CompetiTestDone = { fg = p.cyan },
		CompetiTestCorrect = { fg = p.green, bold = true },
		CompetiTestWarning = { fg = p.yellow, bold = true },
		CompetiTestWrong = { fg = p.red, bold = true },
	}

	for group, opts in pairs(groups) do
		set_hl(group, opts)
	end

	M.apply_hud_groups(p)
end

return M
