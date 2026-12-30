local M = {}

local luv = vim.uv or vim.loop
local sound = require("priyanshu.evangelion.sound")

local active_session = nil

local spinners = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" }
local bar_frames = {
	"[▰▱▱▱▱▱]",
	"[▰▰▱▱▱▱]",
	"[▰▰▰▱▱▱]",
	"[▱▰▰▰▱▱]",
	"[▱▱▰▰▰▱]",
	"[▱▱▱▰▰▰]",
	"[▱▱▱▱▰▰]",
	"[▱▱▱▱▱▰]",
}

local m1_tasks = { "AST  ", "TYPES", "IR   ", "LINK " }
local m2_tasks = { "STACK", "BOUND", "MEM  ", "GUARD" }
local m3_tasks = { "I/O  ", "TRACE", "DIFF ", "JUDGE" }

local function fit_cell(s, width)
	s = tostring(s or "")
	local w = vim.fn.strdisplaywidth(s)
	if w > width then
		return vim.fn.strcharpart(s, 0, math.max(0, width - 1)) .. "…"
	end
	return s .. string.rep(" ", width - w)
end

local function hex_code(frame, seed)
	local val = (frame * 7919 + seed * 104729) % 0x10000
	return string.format("0x%04X", val)
end

local function hl_pattern(buf, ns, lnum, line, pat, hl, plain)
	local start_idx = 1
	while true do
		local s, e = line:find(pat, start_idx, plain)
		if not s then
			break
		end
		if e <= #line then
			vim.api.nvim_buf_set_extmark(buf, ns, lnum, s - 1, {
				end_col = e,
				hl_group = hl,
				priority = 200,
			})
		end
		start_idx = e + 1
	end
end

local function stop_session_timer(s)
	if s and s.timer and not s.timer:is_closing() then
		s.timer:stop()
		s.timer:close()
	end
end

local function stop_active_session()
	if not active_session then
		return
	end
	local s = active_session
	active_session = nil
	s.finished = true
	stop_session_timer(s)
	sound.stop_all()
	if s.win and vim.api.nvim_win_is_valid(s.win) then
		pcall(vim.api.nvim_win_close, s.win, true)
	end
end

local function evaluate_runner_state(r)
	local has_compile = r.compile == true
	local comp = has_compile and r.tcdata and r.tcdata[1] or nil
	local compile_done = (not has_compile)
		or (
			comp ~= nil
			and comp.running == false
			and comp.exit_code ~= nil
			and comp.status ~= ""
			and comp.status ~= "RUNNING"
		)
	local compile_ok = (not has_compile)
		or (compile_done and comp.exit_code == 0 and not comp.killed and comp.status ~= "FAILED")
	local compile_has_warn = has_compile
		and compile_ok
		and comp.stderr ~= nil
		and table.concat(comp.stderr, ""):match("%S") ~= nil

	local tc_start = has_compile and 2 or 1
	local tcdata = r.tcdata or {}
	local total_tcs = math.max(0, #tcdata - (has_compile and 1 or 0))
	local passed_tcs = 0

	local all_exec_done = true
	local has_rte = false
	local has_wa = false
	if compile_done and not compile_ok then
		all_exec_done = true
	else
		for i = tc_start, #tcdata do
			local tc = tcdata[i]
			if not tc or tc.running ~= false or tc.status == "" or tc.status == "RUNNING" then
				all_exec_done = false
			else
				local st = tc.status or ""
				if st == "CORRECT" or st == "DONE" then
					passed_tcs = passed_tcs + 1
				elseif
					st:match("^RET ")
					or st:match("^SIG ")
					or st == "TIMEOUT"
					or st == "FAILED"
					or st == "KILLED"
				then
					has_rte = true
				elseif st == "WRONG" then
					has_wa = true
				end
			end
		end
	end

	return {
		has_compile = has_compile,
		compile_done = compile_done,
		compile_ok = compile_ok,
		compile_has_warn = compile_has_warn,
		total_tcs = total_tcs,
		passed_tcs = passed_tcs,
		all_exec_done = all_exec_done,
		has_rte = has_rte,
		has_wa = has_wa,
	}
end

local function core_hl(state)
	if state.kind == "ok" then
		return "NervGreen"
	elseif state.kind == "warn" then
		return "NervYellow"
	elseif state.kind == "err" then
		return "NervRed"
	end
	return state.hl or "NervCyan"
end

function M.run()
	local bufnr = vim.api.nvim_get_current_buf()
	local orig_win = vim.api.nvim_get_current_win()
	local filepath = vim.api.nvim_buf_get_name(bufnr)

	if filepath == "" then
		vim.notify("MAGI: Save buffer to a file before compiling", vim.log.levels.WARN)
		return
	end

	-- Ensure CompetiTest plugin is loaded and usable
	local ok_ct, ct_config = pcall(require, "competitest.config")
	if not ok_ct then
		vim.notify("MAGI: competitest.nvim not available", vim.log.levels.ERROR)
		return
	end
	local ct_testcases = require("competitest.testcases")
	local ct_commands = require("competitest.commands")
	local ct_runner = require("competitest.runner")

	ct_config.load_buffer_config(bufnr)
	local buf_cfg = ct_config.get_buffer_config(bufnr)
	local tctbl = ct_testcases.buf_get_testcases(bufnr)

	if not ct_commands.runners[bufnr] then
		local r_new = ct_runner:new(bufnr)
		if not r_new then
			return
		end
		ct_commands.runners[bufnr] = r_new
		vim.api.nvim_create_autocmd("BufUnload", {
			buffer = bufnr,
			once = true,
			callback = function()
				ct_commands.remove_runner(bufnr)
			end,
		})
	end

	local r = ct_commands.runners[bufnr]
	if r.ui and r.ui.ui_visible then
		pcall(function()
			r.ui:hide_ui()
		end)
	end

	local target_name = vim.fn.fnamemodify(filepath, ":t")
	local ft = vim.bo[bufnr].filetype
	local compiler_name = (buf_cfg.compile_command and buf_cfg.compile_command[ft] and buf_cfg.compile_command[ft].exec)
		or (ft ~= "" and (ft .. "-interp") or "runtime")

	-- Close any prior MAGI animation before starting a new run
	stop_active_session()

	-- Kick off real CompetiTest compilation & testcase execution in background
	r:set_restore_winid(orig_win)
	r:kill_all_processes()
	r:run_testcases(tctbl, true)

	-- Open 70x19 floating MAGI deliberation console
	local width, height = 70, 19
	local col = math.max(0, math.floor((vim.o.columns - width) / 2))
	local row = math.max(0, math.floor((vim.o.lines - height) / 2))

	local anim_buf = vim.api.nvim_create_buf(false, true)
	vim.bo[anim_buf].bufhidden = "wipe"
	vim.bo[anim_buf].filetype = "magicompile"

	local win = vim.api.nvim_open_win(anim_buf, true, {
		relative = "editor",
		width = width,
		height = height,
		col = col,
		row = row,
		style = "minimal",
		border = "none",
		zindex = 60,
	})

	local ns = vim.api.nvim_create_namespace("nerv_magi_compile")
	local timer = luv.new_timer()
	local start_hr = luv.hrtime()

	local session = {
		win = win,
		buf = anim_buf,
		timer = timer,
		orig_win = orig_win,
		runner = r,
		finished = false,
		consensus_reached = false,
		m3_locked_at = nil,
		final_elapsed_ms = nil,
		frame = 0,
		m1 = { locked = false, kind = "think" },
		m2 = { locked = false, kind = "think" },
		m3 = { locked = false, kind = "think" },
	}
	active_session = session

	local function close_hud_only()
		if session.finished then
			return
		end
		stop_active_session()
		if vim.api.nvim_win_is_valid(orig_win) then
			pcall(vim.api.nvim_set_current_win, orig_win)
		end
	end

	local function open_competitest_ui()
		if session.finished then
			return
		end
		stop_active_session()
		if vim.api.nvim_win_is_valid(orig_win) then
			pcall(vim.api.nvim_set_current_win, orig_win)
		end
		r:set_restore_winid(orig_win)
		if r.ui then
			r.ui.update_windows = true
			r.ui.update_details = true
		end
		r:show_ui()
	end

	vim.keymap.set("n", "<CR>", open_competitest_ui, { buffer = anim_buf, nowait = true, silent = true })
	vim.keymap.set("n", "<Space>", open_competitest_ui, { buffer = anim_buf, nowait = true, silent = true })
	vim.keymap.set("n", "q", close_hud_only, { buffer = anim_buf, nowait = true, silent = true })
	vim.keymap.set("n", "<Esc>", close_hud_only, { buffer = anim_buf, nowait = true, silent = true })
	vim.keymap.set("n", "m", function()
		sound.toggle()
	end, { buffer = anim_buf, nowait = true, silent = true })

	local function render_frame()
		if session.finished then
			return
		end
		if not vim.api.nvim_buf_is_valid(anim_buf) or not vim.api.nvim_win_is_valid(win) then
			stop_active_session()
			return
		end

		session.frame = session.frame + 1
		local frame = session.frame
		local elapsed_ms = session.final_elapsed_ms or ((luv.hrtime() - start_hr) / 1e6)
		local st = evaluate_runner_state(r)
		local flicker_hl = (frame % 2 == 0) and "NervCyan" or "NervOrange"

		if frame == 1 then
			sound.play("magi_init", 0.42)
		elseif not session.m3.locked and frame > 2 and frame % 4 == 0 then
			sound.play("magi_tick", 0.16)
		end

		-- AI 1: MELCHIOR • 1 [SCIENTIST] — Compiler & Syntax Analysis
		if not session.m1.locked and st.compile_done and elapsed_ms >= 380 then
			if not st.compile_ok then
				session.m1 = { locked = true, kind = "err", line1 = "✖ BUILD   FAULT", line2 = "[▰▰▰▰▰▰] REJECT" }
			elseif st.compile_has_warn then
				session.m1 = { locked = true, kind = "warn", line1 = "▲ BUILD   WARN ", line2 = "[▰▰▰▰▰▰] PASS  " }
			else
				session.m1 = { locked = true, kind = "ok", line1 = "● BUILD   CLEAN", line2 = "[▰▰▰▰▰▰] PASS  " }
			end
			sound.play("magi_lock_1", 0.42)
		elseif not session.m1.locked then
			local sp = spinners[(frame % #spinners) + 1]
			local task = m1_tasks[(math.floor(frame / 3) % #m1_tasks) + 1]
			local bar = bar_frames[(frame % #bar_frames) + 1]
			session.m1 = {
				locked = false,
				kind = "think",
				hl = flicker_hl,
				line1 = sp .. " " .. task .. " " .. hex_code(frame, 1),
				line2 = bar .. " THINK ",
			}
		end

		-- AI 2: BALTHASAR • 2 [MOTHER] — Memory, Bounds & Runtime Guard
		if not session.m2.locked and session.m1.locked and st.all_exec_done and elapsed_ms >= 700 then
			if not st.compile_ok then
				session.m2 = { locked = true, kind = "err", line1 = "✖ HALTED BY M-1", line2 = "[▱▱▱▱▱▱] ABORT " }
			elseif st.has_rte then
				session.m2 = { locked = true, kind = "err", line1 = "✖ RUNTIME FAULT", line2 = "[▰▰▰▰▰▰] REJECT" }
			else
				session.m2 = { locked = true, kind = "ok", line1 = "● GUARD   SAFE ", line2 = "[▰▰▰▰▰▰] PASS  " }
			end
			sound.play("magi_lock_2", 0.42)
		elseif not session.m2.locked then
			local sp = spinners[((frame + 3) % #spinners) + 1]
			local task = m2_tasks[(math.floor(frame / 3) % #m2_tasks) + 1]
			local bar = bar_frames[((frame + 2) % #bar_frames) + 1]
			session.m2 = {
				locked = false,
				kind = "think",
				hl = flicker_hl,
				line1 = sp .. " " .. task .. " " .. hex_code(frame, 2),
				line2 = bar .. " THINK ",
			}
		end

		-- AI 3: CASPER • 3 [WOMAN] — Testcase I/O & Output Oracle
		if not session.m3.locked and session.m2.locked and st.all_exec_done and elapsed_ms >= 1020 then
			if not st.compile_ok then
				session.m3 = { locked = true, kind = "err", line1 = "✖ HALTED BY M-1", line2 = "[▱▱▱▱▱▱] ABORT " }
			elseif st.has_rte then
				session.m3 = { locked = true, kind = "err", line1 = "✖ EXEC  ABORTED", line2 = "[▰▰▰▰▰▰] REJECT" }
			elseif st.has_wa then
				session.m3 = { locked = true, kind = "warn", line1 = "▲ OUTPUT  DRIFT", line2 = "[▰▰▰▰▰▰] DISPUT" }
			elseif st.total_tcs == 0 then
				session.m3 = { locked = true, kind = "ok", line1 = "● BINARY  READY", line2 = "[▰▰▰▰▰▰] PASS  " }
			else
				session.m3 = { locked = true, kind = "ok", line1 = "● ORACLE  MATCH", line2 = "[▰▰▰▰▰▰] PASS  " }
			end
			session.m3_locked_at = elapsed_ms
			sound.play("magi_lock_3", 0.42)
		elseif not session.m3.locked then
			local sp = spinners[((frame + 6) % #spinners) + 1]
			local task = m3_tasks[(math.floor(frame / 3) % #m3_tasks) + 1]
			local bar = bar_frames[((frame + 5) % #bar_frames) + 1]
			session.m3 = {
				locked = false,
				kind = "think",
				hl = flicker_hl,
				line1 = sp .. " " .. task .. " " .. hex_code(frame, 3),
				line2 = bar .. " THINK ",
			}
		end

		-- Determine center consensus box
		local consensus_text = " MAGI : DELIBERATING  "
		local consensus_hl = "NervCyan"
		local footer_status = "STATUS : 3-CORE DELIBERATION ACTIVE..."

		if session.m1.locked and session.m2.locked and session.m3.locked and session.m3_locked_at and (elapsed_ms - session.m3_locked_at) >= 180 then
			local just_locked = not session.consensus_reached
			if just_locked then
				session.consensus_reached = true
				session.final_elapsed_ms = elapsed_ms
				stop_session_timer(session)
				sound.stop_all()
			end
			if (not st.compile_ok) or st.has_rte then
				consensus_text = " CONSENSUS : REJECTED "
				consensus_hl = "NervEmergencyBanner"
				footer_status = "STATUS : FAULT DETECTED // VIEW ERRORS"
				if just_locked then
					sound.play("magi_rejected", 0.48)
				end
			elseif st.has_wa or st.compile_has_warn then
				consensus_text = " CONSENSUS : DISPUTED "
				consensus_hl = "NervHazardBanner"
				footer_status = "STATUS : OUTPUT DRIFT // INSPECT DIFF"
				if just_locked then
					sound.play("magi_disputed", 0.45)
				end
			else
				consensus_text = " CONSENSUS : APPROVED "
				consensus_hl = "NervGreenBanner"
				footer_status = "STATUS : 3/3 APPROVED // READY"
				if just_locked then
					sound.play("magi_approved", 0.48)
				end
			end
		end

		local target_cell = fit_cell("TARGET : " .. target_name, 40)
		local comp_cell = fit_cell("COMPILER : " .. compiler_name, 24)
		local elapsed_str = string.format("ELAPSED : %.2fs", elapsed_ms / 1000)
		local cases_str
		if st.all_exec_done and st.compile_ok and st.total_tcs > 0 then
			cases_str = string.format("CASES   : %02d/%02d", st.passed_tcs, st.total_tcs)
		else
			cases_str = string.format("CASES   : %02d", st.total_tcs)
		end

		local lines = {
			" ◢◤ FILE:MAGI_SYS // COMPILER DELIBERATION            PRIORITY:AAA ◢◤ ",
			" ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓ ",
			" ┃ " .. target_cell .. comp_cell .. " ┃ ",
			" ┃                       ┏━━━━━━━━━━━━━━━━━━┓                       ┃ ",
			" ┃                       ┃   BALTHASAR • 2  ┃                       ┃ ",
			" ┃                       ┃     [MOTHER]     ┃                       ┃ ",
			" ┃                       ┃ " .. fit_cell(session.m2.line1, 16) .. " ┃                       ┃ ",
			" ┃                       ┃ " .. fit_cell(session.m2.line2, 16) .. " ┃                       ┃ ",
			" ┃                       ┗━━━━━━━━┳━━━━━━━━━┛                       ┃ ",
			" ┃                    ┏━━━━━━━━━━━┻━━━━━━━━━━━━┓                    ┃ ",
			" ┃                    ┃ " .. fit_cell(consensus_text, 22) .. " ┃                    ┃ ",
			" ┃  ┏━━━━━━━━━━━━━━━━━┻┓                      ┏┻━━━━━━━━━━━━━━━━━┓  ┃ ",
			" ┃  ┃   MELCHIOR • 1   ┃" .. fit_cell("   ◄═══[ LINK ]═══►", 22) .. "┃    CASPER • 3    ┃  ┃ ",
			" ┃  ┃   [SCIENTIST]    ┃" .. fit_cell("    " .. elapsed_str, 22) .. "┃     [WOMAN]      ┃  ┃ ",
			" ┃  ┃ " .. fit_cell(session.m1.line1, 16) .. " ┃" .. fit_cell("    " .. cases_str, 22) .. "┃ " .. fit_cell(session.m3.line1, 16) .. " ┃  ┃ ",
			" ┃  ┃ " .. fit_cell(session.m1.line2, 16) .. " ┃" .. string.rep(" ", 22) .. "┃ " .. fit_cell(session.m3.line2, 16) .. " ┃  ┃ ",
			" ┃  ┗━━━━━━━━━━━━━━━━━━┛                      ┗━━━━━━━━━━━━━━━━━━┛  ┃ ",
			" ┃  " .. fit_cell(footer_status, 42) .. "[<CR>] UI  [q] CLOSE  ┃ ",
			" ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛ ",
		}

		vim.bo[anim_buf].modifiable = true
		vim.api.nvim_buf_set_lines(anim_buf, 0, -1, false, lines)
		vim.bo[anim_buf].modifiable = false

		-- Apply dynamic multi-color extmarks
		vim.api.nvim_buf_clear_namespace(anim_buf, ns, 0, -1)
		for i, line in ipairs(lines) do
			local lnum = i - 1
			hl_pattern(anim_buf, ns, lnum, line, "┏", "NervBoxBorder", true)
			hl_pattern(anim_buf, ns, lnum, line, "┓", "NervBoxBorder", true)
			hl_pattern(anim_buf, ns, lnum, line, "┗", "NervBoxBorder", true)
			hl_pattern(anim_buf, ns, lnum, line, "┛", "NervBoxBorder", true)
			hl_pattern(anim_buf, ns, lnum, line, "━+", "NervBoxBorder", false)
			hl_pattern(anim_buf, ns, lnum, line, "┃", "NervBoxBorder", true)
			hl_pattern(anim_buf, ns, lnum, line, "┳", "NervBoxBorder", true)
			hl_pattern(anim_buf, ns, lnum, line, "┻", "NervBoxBorder", true)
			hl_pattern(anim_buf, ns, lnum, line, "◢◤", "NervHazard", true)
			hl_pattern(anim_buf, ns, lnum, line, "BALTHASAR • 2", "NervCyan", true)
			hl_pattern(anim_buf, ns, lnum, line, "MELCHIOR • 1", "NervCyan", true)
			hl_pattern(anim_buf, ns, lnum, line, "CASPER • 3", "NervCyan", true)
			hl_pattern(anim_buf, ns, lnum, line, "[MOTHER]", "NervPurple", true)
			hl_pattern(anim_buf, ns, lnum, line, "[SCIENTIST]", "NervPurple", true)
			hl_pattern(anim_buf, ns, lnum, line, "[WOMAN]", "NervPurple", true)
			hl_pattern(anim_buf, ns, lnum, line, "◄═══[ LINK ]═══►", "NervHazard", true)
			hl_pattern(anim_buf, ns, lnum, line, "PRIORITY:AAA", "NervYellow", true)
			hl_pattern(anim_buf, ns, lnum, line, "[<CR>] UI", "NervGreen", true)
			hl_pattern(anim_buf, ns, lnum, line, "[q] CLOSE", "NervAmberDim", true)
		end

		-- Core status lines
		local m2_hl = core_hl(session.m2)
		hl_pattern(anim_buf, ns, 6, lines[7], session.m2.line1, m2_hl, true)
		hl_pattern(anim_buf, ns, 7, lines[8], session.m2.line2, m2_hl, true)

		local m1_hl = core_hl(session.m1)
		hl_pattern(anim_buf, ns, 14, lines[15], session.m1.line1, m1_hl, true)
		hl_pattern(anim_buf, ns, 15, lines[16], session.m1.line2, m1_hl, true)

		local m3_hl = core_hl(session.m3)
		hl_pattern(anim_buf, ns, 14, lines[15], session.m3.line1, m3_hl, true)
		hl_pattern(anim_buf, ns, 15, lines[16], session.m3.line2, m3_hl, true)

		-- Center consensus plate
		hl_pattern(anim_buf, ns, 10, lines[11], consensus_text, consensus_hl, true)
	end

	render_frame()
	timer:start(
		60,
		60,
		vim.schedule_wrap(function()
			render_frame()
		end)
	)
end

return M
