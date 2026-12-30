local palette = require("priyanshu.evangelion.palette")
local highlights = require("priyanshu.evangelion.highlights")

local M = {}

M.border = "single"
M.telescope_borderchars = { "━", "┃", "━", "┃", "┏", "┓", "┛", "┗" }
M.winbar_enabled = false

local scheme_cycle = { "evangelion", "evangelion-magi", "evangelion-unit02" }

local excluded_winbar_fts = {
	alpha = true,
	NvimTree = true,
	TelescopePrompt = true,
	CompetiTest = true,
	["dap-repl"] = true,
	dapui_watches = true,
	dapui_stacks = true,
	dapui_breakpoints = true,
	dapui_scopes = true,
	dapui_console = true,
	lazy = true,
	mason = true,
	themery = true,
	qf = true,
	help = true,
}

local mode_map = {
	n = { "NervGreenBanner", "NORMAL" },
	no = { "NervGreenBanner", "NORMAL" },
	nov = { "NervGreenBanner", "NORMAL" },
	noV = { "NervGreenBanner", "NORMAL" },
	i = { "NervHazardBanner", "INSERT" },
	ic = { "NervHazardBanner", "INSERT" },
	ix = { "NervHazardBanner", "INSERT" },
	v = { "NervPurpleBanner", "VISUAL" },
	V = { "NervPurpleBanner", "VISUAL" },
	["\22"] = { "NervPurpleBanner", "VISUAL" },
	s = { "NervPurpleBanner", "SELECT" },
	S = { "NervPurpleBanner", "SELECT" },
	["\19"] = { "NervPurpleBanner", "SELECT" },
	R = { "NervEmergencyBanner", "REPLACE" },
	Rc = { "NervEmergencyBanner", "REPLACE" },
	Rx = { "NervEmergencyBanner", "REPLACE" },
	Rv = { "NervEmergencyBanner", "REPLACE" },
	c = { "NervCyanBanner", "COMMAND" },
	cv = { "NervCyanBanner", "COMMAND" },
	ce = { "NervCyanBanner", "COMMAND" },
	t = { "NervHazardBanner", "TERM" },
}

local function esc(str)
	return tostring(str or ""):gsub("%%", "%%%%")
end

local function read_git_branch(bufnr)
	bufnr = bufnr or vim.api.nvim_get_current_buf()
	if not vim.api.nvim_buf_is_valid(bufnr) then
		return ""
	end

	local bufname = vim.api.nvim_buf_get_name(bufnr)
	local start_dir
	if bufname ~= "" then
		start_dir = vim.fn.fnamemodify(bufname, ":p:h")
	else
		start_dir = vim.fn.getcwd()
	end

	local git_path = vim.fs.find(".git", { upward = true, path = start_dir })[1]
	if not git_path then
		vim.b[bufnr].nerv_git_branch = ""
		return ""
	end

	local head_path = git_path .. "/HEAD"
	if vim.fn.isdirectory(git_path) == 0 then
		-- Worktree or submodule .git file: "gitdir: <path>"
		local gf = io.open(git_path, "r")
		if gf then
			local line = gf:read("*l")
			gf:close()
			local gitdir = line and line:match("^gitdir:%s*(.+)$")
			if gitdir then
				if not gitdir:match("^/") then
					gitdir = vim.fn.fnamemodify(git_path, ":h") .. "/" .. gitdir
				end
				head_path = gitdir .. "/HEAD"
			end
		end
	end

	local f = io.open(head_path, "r")
	if not f then
		vim.b[bufnr].nerv_git_branch = ""
		return ""
	end
	local head = f:read("*l") or ""
	f:close()

	local branch = head:match("^ref:%s*refs/heads/(.+)$")
	if not branch then
		branch = head:match("^ref:%s*.+/([^/]+)$")
	end
	if not branch and #head >= 7 then
		branch = head:sub(1, 7)
	end

	branch = branch or ""
	vim.b[bufnr].nerv_git_branch = branch
	return branch
end

local function diag_telemetry(bufnr)
	bufnr = bufnr or 0
	local counts = vim.diagnostic.count(bufnr)
	local errs = counts[vim.diagnostic.severity.ERROR] or 0
	local warns = counts[vim.diagnostic.severity.WARN] or 0
	local sync = math.max(0.0, 100.0 - (errs * 14.8) - (warns * 3.1))
	return errs, warns, sync
end

local function should_show_winbar(win)
	if not M.winbar_enabled then
		return false
	end
	if not vim.api.nvim_win_is_valid(win) then
		return false
	end
	local win_cfg = vim.api.nvim_win_get_config(win)
	if win_cfg.relative and win_cfg.relative ~= "" then
		return false
	end
	local buf = vim.api.nvim_win_get_buf(win)
	if not vim.api.nvim_buf_is_valid(buf) then
		return false
	end
	if vim.bo[buf].buftype ~= "" then
		return false
	end
	if excluded_winbar_fts[vim.bo[buf].filetype] then
		return false
	end
	return true
end

local function update_winbar_for_win(win)
	if not vim.api.nvim_win_is_valid(win) then
		return
	end
	if should_show_winbar(win) then
		vim.wo[win].winbar = "%!v:lua.NervWinbar()"
	else
		vim.wo[win].winbar = ""
	end
end

local function refresh_all_winbars()
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		update_winbar_for_win(win)
	end
end

_G.NervStatusline = function()
	local mode_info = mode_map[vim.fn.mode()] or { "NervGreenBanner", "NORMAL" }
	local mode_hl, mode_label = mode_info[1], mode_info[2]

	local bufname = vim.api.nvim_buf_get_name(0)
	local filename = bufname ~= "" and esc(vim.fn.fnamemodify(bufname, ":t")) or "[No Name]"
	local mod = vim.bo.modified and " %#NervOrange#●" or ""
	local ro = vim.bo.readonly and " %#NervAmberDim#[RO]" or ""

	local branch = vim.b.nerv_git_branch
	if branch == nil then
		branch = read_git_branch(0)
	end
	local git_seg = (branch ~= "") and ("  %#NervAmberDim#" .. esc(branch)) or ""

	local errs, warns = diag_telemetry(0)
	local diag_seg = (errs > 0 and ("%#NervRed#E:" .. errs .. "  ") or "")
		.. (warns > 0 and ("%#NervYellow#W:" .. warns .. "  ") or "")

	local ft = vim.bo.filetype
	ft = (ft ~= "") and esc(ft) or ""
	local clients = vim.lsp.get_clients({ bufnr = 0 })
	local lsp_name = (#clients > 0) and esc(clients[1].name) or ""
	local ft_lsp = ""
	if ft ~= "" and lsp_name ~= "" then
		ft_lsp = ft .. " · " .. lsp_name
	elseif ft ~= "" then
		ft_lsp = ft
	elseif lsp_name ~= "" then
		ft_lsp = lsp_name
	end

	return table.concat({
		"%#", mode_hl, "# ", mode_label, " ",
		"%#NervStatusBg#  ", filename, mod, ro, git_seg,
		"%=",
		diag_seg,
		"%#NervAmberDim#", ft_lsp,
		"   %#NervStatusBg#%l:%c  %#NervAmberDim#%p%% ",
	})
end

_G.NervWinbar = function()
	local buf = vim.api.nvim_get_current_buf()
	local bufname = vim.api.nvim_buf_get_name(buf)
	local rel_path
	if bufname == "" then
		rel_path = "[No Name]"
	else
		local rel = vim.fn.fnamemodify(bufname, ":.")
		rel_path = esc(rel ~= "" and rel or vim.fn.fnamemodify(bufname, ":t"))
	end
	local ft = vim.bo[buf].filetype
	ft = (ft ~= "") and esc(ft) or ""

	local errs, warns = diag_telemetry(buf)
	local m1 = (errs == 0) and "%#NervGreen#OK" or ("%#NervRed#" .. errs)
	local b2 = (warns == 0) and "%#NervGreen#OK" or ("%#NervYellow#" .. warns)
	local c3 = (not vim.bo[buf].modified) and "%#NervGreen#SYNC" or "%#NervOrange#MOD"

	return table.concat({
		"%#NervWinbarBg#  %#NervStatusBg#", rel_path,
		(ft ~= "" and ("  %#NervAmberDim#" .. ft) or ""),
		"%=",
		"%#NervAmberDim#M1:", m1,
		"  %#NervAmberDim#B2:", b2,
		"  %#NervAmberDim#C3:", c3,
		"%#NervWinbarBg#  ",
	})
end

function M.cycle_mode()
	local current = vim.g.colors_name
	local idx = 1
	for i, name in ipairs(scheme_cycle) do
		if name == current then
			idx = (i % #scheme_cycle) + 1
			break
		end
	end
	local next_scheme = scheme_cycle[idx]
	require("priyanshu.theme_manager").set_theme(next_scheme)
	vim.notify(
		"◢◤ MAGI SYSTEM // ACTIVE PALETTE: " .. next_scheme:upper(),
		vim.log.levels.INFO,
		{ title = "NERV // UNIT SWITCH" }
	)
end

function M.toggle_winbar()
	M.winbar_enabled = not M.winbar_enabled
	refresh_all_winbars()
	vim.notify(
		M.winbar_enabled and "◢◤ MAGI TACTICAL WINBAR: ONLINE" or "◢◤ MAGI TACTICAL WINBAR: OFFLINE",
		vim.log.levels.INFO,
		{ title = "MAGI // HUD" }
	)
end

function M.open_status_float()
	local cur_buf = vim.api.nvim_get_current_buf()
	local p = palette.get(vim.g.colors_name)
	local tm = require("priyanshu.theme_manager")
	local errs, warns, sync = diag_telemetry(cur_buf)
	local clients = vim.lsp.get_clients({ bufnr = cur_buf })
	local lsp_status = (#clients > 0) and ("UMBILICAL CONNECTED (" .. clients[1].name:upper() .. ")")
		or "INTERNAL BATTERY (NO LSP)"
	local transparent_str = tm.is_transparent() and "ENABLED" or "DISABLED"
	local winbar_str = M.winbar_enabled and "ONLINE" or "OFFLINE"

	local mel_status = (errs == 0) and "ONLINE [OK]" or ("ALERT  [ERR:" .. errs .. "]")
	local bal_status = (warns == 0) and "ONLINE [OK]" or ("CAUTION[WARN:" .. warns .. "]")
	local cas_status = (not vim.bo[cur_buf].modified) and "ONLINE [SYNC]" or "ACTIVE [DRIFT]"

	local lines = {
		"◢◤◢◤◢◤◢◤   TOKYO-3 CENTRAL DOGMA // SYSTEM TELEMETRY   ◢◤◢◤◢◤◢◤",
		"━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
		string.format(" ACTIVE UNIT   : %s (%s)", p.unit_full, vim.g.colors_name or "unknown"),
		string.format(" TRANSPARENCY  : %s   │   MAGI WINBAR : %s", transparent_str, winbar_str),
		string.format(" POWER SUPPLY  : %s", lsp_status),
		string.format(" SYNC RATIO    : %.1f%%   │   ERRORS: %d   │   WARNINGS: %d", sync, errs, warns),
		"━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
		" MAGI BIO-COMPUTER CONSENSUS TRIAD",
		string.format("   MELCHIOR • 1  [SCIENTIST]  ● %s", mel_status),
		string.format("   BALTHASAR • 2 [MOTHER]     ● %s", bal_status),
		string.format("   CASPER • 3    [WOMAN]      ● %s", cas_status),
		"━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
		" TACTICAL KEYMAP CONTROLS",
		"   <leader>te  EVA-01 Test Type palette (default)",
		"   <leader>tm  MAGI Supercomputer CRT palette",
		"   <leader>ta  EVA-02 Production Model palette",
		"   <leader>tc  Cycle Evangelion / MAGI units  (:NervMode)",
		"   <leader>tw  Toggle MAGI tactical winbar    (:NervHUD)",
		"   <leader>ts  Open this telemetry console    (:NervStatus)",
		"   <leader>tv  Toggle MAGI sound effects      (:NervSound)",
		"   <leader>scr MAGI 3-AI compile & run        (:NervCompile)",
		"   <leader>tt  Toggle transparency",
		"   <leader>th  Open Themery live preview",
		"   <leader>h   Return to MAGI dashboard",
		"━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
		"   PRESS [q] OR [<Esc>] TO DISENGAGE TELEMETRY OVERLAY",
	}

	local buf = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
	vim.bo[buf].modifiable = false
	vim.bo[buf].bufhidden = "wipe"
	vim.bo[buf].filetype = "nervstatus"

	local width = 67
	local height = #lines
	local col = math.max(0, math.floor((vim.o.columns - width) / 2))
	local row = math.max(0, math.floor((vim.o.lines - height) / 2))

	local win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		col = col,
		row = row,
		style = "minimal",
		border = M.border,
		title = " ◢◤ CENTRAL DOGMA // MAGI TELEMETRY & CONTROLS ◢◤ ",
		title_pos = "center",
	})

	local ns = vim.api.nvim_create_namespace("nerv_status_float")
	local patterns = {
		{ "◢◤", "NervHazard" },
		{ "━+", "NervBoxBorder" },
		{ "TOKYO%-3 CENTRAL DOGMA // SYSTEM TELEMETRY", "NervYellow" },
		{ "MAGI BIO%-COMPUTER CONSENSUS TRIAD", "NervCyan" },
		{ "TACTICAL KEYMAP CONTROLS", "NervCyan" },
		{ "MELCHIOR • 1", "NervCyan" },
		{ "BALTHASAR • 2", "NervCyan" },
		{ "CASPER • 3", "NervCyan" },
		{ "%[SCIENTIST%]", "NervPurple" },
		{ "%[MOTHER%]", "NervPurple" },
		{ "%[WOMAN%]", "NervPurple" },
		{ "ONLINE %[OK%]", "NervGreen" },
		{ "ONLINE %[SYNC%]", "NervGreen" },
		{ "ACTIVE %[DRIFT%]", "NervOrange" },
		{ "ALERT  %[ERR:%d+%]", "NervRed" },
		{ "CAUTION%[WARN:%d+%]", "NervYellow" },
		{ "<leader>t[emacwsth]", "NervGreen" },
		{ "<leader>h", "NervGreen" },
		{ "PRESS %[q%] OR %[<Esc>%] TO DISENGAGE TELEMETRY OVERLAY", "NervAmberDim" },
	}
	for lnum, line in ipairs(lines) do
		for _, spec in ipairs(patterns) do
			local pat, hl = spec[1], spec[2]
			local start_idx = 1
			while true do
				local s, e = line:find(pat, start_idx)
				if not s then
					break
				end
				vim.api.nvim_buf_set_extmark(buf, ns, lnum - 1, s - 1, {
					end_col = e,
					hl_group = hl,
				})
				start_idx = e + 1
			end
		end
	end

	local function close()
		if vim.api.nvim_win_is_valid(win) then
			vim.api.nvim_win_close(win, true)
		end
	end
	vim.keymap.set("n", "q", close, { buffer = buf, nowait = true, silent = true })
	vim.keymap.set("n", "<Esc>", close, { buffer = buf, nowait = true, silent = true })
end

function M.setup()
	vim.opt.laststatus = 3
	vim.opt.showmode = false
	vim.opt.cursorline = false
	vim.opt.signcolumn = "yes"
	vim.opt.fillchars:append({
		vert = "│",
		horiz = "─",
		horizup = "┴",
		horizdown = "┬",
		vertleft = "┤",
		vertright = "├",
		verthoriz = "┼",
		eob = " ",
	})

	vim.diagnostic.config({
		severity_sort = true,
		virtual_text = {
			prefix = "▪",
			spacing = 2,
		},
		signs = {
			text = {
				[vim.diagnostic.severity.ERROR] = "▎",
				[vim.diagnostic.severity.WARN] = "▎",
				[vim.diagnostic.severity.INFO] = "▎",
				[vim.diagnostic.severity.HINT] = "▎",
			},
		},
		float = {
			border = "single",
			source = "if_many",
		},
	})

	-- Ensure HUD highlight groups exist for the active colorscheme
	highlights.apply_hud_groups(palette.get(vim.g.colors_name))

	vim.o.statusline = "%!v:lua.NervStatusline()"
	refresh_all_winbars()

	local augroup = vim.api.nvim_create_augroup("NervMagiHUD", { clear = true })

	-- Signal WezTerm when entering/leaving Neovim for automatic font-size switching
	local function set_wezterm_user_var(name, val)
		if not (vim.env.TERM_PROGRAM == "WezTerm" or vim.env.WEZTERM_PANE) then
			return
		end
		if #vim.api.nvim_list_uis() == 0 then
			return
		end
		local b64 = vim.base64.encode(tostring(val))
		local seq = "\27]1337;SetUserVar=" .. name .. "=" .. b64 .. "\7"
		if vim.env.TMUX then
			seq = "\27Ptmux;\27" .. seq .. "\27\\"
		end
		pcall(vim.api.nvim_ui_send, seq)
	end

	vim.api.nvim_create_autocmd({ "VimEnter", "VimResume", "FocusGained" }, {
		group = augroup,
		callback = function()
			set_wezterm_user_var("IS_NVIM", "1")
		end,
	})

	vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
		group = augroup,
		callback = function()
			set_wezterm_user_var("IS_NVIM", "0")
		end,
	})

	if vim.v.vim_did_enter == 1 then
		set_wezterm_user_var("IS_NVIM", "1")
	end

	vim.api.nvim_create_autocmd("ColorScheme", {
		group = augroup,
		pattern = "*",
		callback = function(args)
			highlights.apply_hud_groups(palette.get(vim.g.colors_name or args.match))
		end,
	})

	vim.api.nvim_create_autocmd({ "BufEnter", "DirChanged", "FocusGained" }, {
		group = augroup,
		callback = function(args)
			read_git_branch(args.buf)
		end,
	})

	vim.api.nvim_create_autocmd({ "BufEnter", "BufWinEnter", "WinEnter", "FileType", "TermOpen" }, {
		group = augroup,
		callback = function()
			update_winbar_for_win(vim.api.nvim_get_current_win())
		end,
	})

	vim.api.nvim_create_autocmd("TextYankPost", {
		group = augroup,
		callback = function()
			if vim.hl and vim.hl.on_yank then
				vim.hl.on_yank({ higroup = "IncSearch", timeout = 160 })
			elseif vim.highlight and vim.highlight.on_yank then
				vim.highlight.on_yank({ higroup = "IncSearch", timeout = 160 })
			end
		end,
	})

	vim.api.nvim_create_user_command("NervMode", M.cycle_mode, { desc = "Cycle Evangelion / MAGI color palettes" })
	vim.api.nvim_create_user_command("NervHUD", M.toggle_winbar, { desc = "Toggle MAGI tactical winbar" })
	vim.api.nvim_create_user_command("NervStatus", M.open_status_float, { desc = "Open MAGI telemetry & controls HUD" })
	vim.api.nvim_create_user_command("NervCompile", function()
		require("priyanshu.evangelion.magi_compile").run()
	end, { desc = "Compile & run via CompetiTest with MAGI 3-AI animation" })
	vim.api.nvim_create_user_command("NervSound", function()
		require("priyanshu.evangelion.sound").toggle()
	end, { desc = "Toggle MAGI sound effects" })
end

return M
