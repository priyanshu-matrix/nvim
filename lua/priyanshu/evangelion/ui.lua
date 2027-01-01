local palette = require("priyanshu.evangelion.palette")
local highlights = require("priyanshu.evangelion.highlights")

local M = {}

M.border = "single"
M.telescope_borderchars = { "━", "┃", "━", "┃", "┏", "┓", "┛", "┗" }

local scheme_cycle = { "evangelion", "evangelion-magi", "evangelion-unit02" }

local function diag_telemetry(bufnr)
	bufnr = bufnr or 0
	local counts = vim.diagnostic.count(bufnr)
	local errs = counts[vim.diagnostic.severity.ERROR] or 0
	local warns = counts[vim.diagnostic.severity.WARN] or 0
	local sync = math.max(0.0, 100.0 - (errs * 14.8) - (warns * 3.1))
	return errs, warns, sync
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

function M.open_status_float()
	local cur_buf = vim.api.nvim_get_current_buf()
	local p = palette.get(vim.g.colors_name)
	local tm = require("priyanshu.theme_manager")
	local errs, warns, sync = diag_telemetry(cur_buf)
	local clients = vim.lsp.get_clients({ bufnr = cur_buf })
	local lsp_status = (#clients > 0) and ("UMBILICAL CONNECTED (" .. clients[1].name:upper() .. ")")
		or "INTERNAL BATTERY (NO LSP)"
	local transparent_str = tm.is_transparent() and "ENABLED" or "DISABLED"

	local mel_status = (errs == 0) and "ONLINE [OK]" or ("ALERT  [ERR:" .. errs .. "]")
	local bal_status = (warns == 0) and "ONLINE [OK]" or ("CAUTION[WARN:" .. warns .. "]")
	local cas_status = (not vim.bo[cur_buf].modified) and "ONLINE [SYNC]" or "ACTIVE [DRIFT]"

	local lines = {
		"◢◤◢◤◢◤◢◤   TOKYO-3 CENTRAL DOGMA // SYSTEM TELEMETRY   ◢◤◢◤◢◤◢◤",
		"━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
		string.format(" ACTIVE UNIT   : %s (%s)", p.unit_full, vim.g.colors_name or "unknown"),
		string.format(" TRANSPARENCY  : %s", transparent_str),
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
		{ "<leader>t[emacvsth]", "NervGreen" },
		{ "<leader>scr", "NervGreen" },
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
	-- Keep current-line highlight disabled while coding; leave statusline,
	-- signcolumn, fillchars, and diagnostic chrome at Neovim defaults.
	vim.opt.cursorline = false

	-- Ensure Nerv* highlight groups exist for Alpha dashboard, :NervStatus, and <leader>scr
	highlights.apply_hud_groups(palette.get(vim.g.colors_name))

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

	vim.api.nvim_create_user_command("NervMode", M.cycle_mode, { desc = "Cycle Evangelion / MAGI color palettes" })
	vim.api.nvim_create_user_command("NervStatus", M.open_status_float, { desc = "Open MAGI telemetry & controls HUD" })
	vim.api.nvim_create_user_command("NervCompile", function()
		require("priyanshu.evangelion.magi_compile").run()
	end, { desc = "Compile & run via CompetiTest with MAGI 3-AI animation" })
	vim.api.nvim_create_user_command("NervSound", function()
		require("priyanshu.evangelion.sound").toggle()
	end, { desc = "Toggle MAGI sound effects" })
end

return M
