return {
	"goolord/alpha-nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	config = function()
		local alpha = require("alpha")
		local dashboard = require("alpha.themes.dashboard")

		-- TOKYO-3 CENTRAL DOGMA // MAGI CONSENSUS HUD (75-column exact)
		dashboard.section.header.val = {
			[[◢◤◢◤◢◤◢◤◢◤◢◤◢◤   T O K Y O - 3   C E N T R A L   D O G M A   ◢◤◢◤◢◤◢◤◢◤◢◤◢◤]],
			[[┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓]],
			[[┃ FILE: MAGI_SYS          ███╗   ██╗███████╗██████╗ ██╗   ██╗   PRI : AAA ┃]],
			[[┃ EXTENTION: 6008         ████╗  ██║██╔════╝██╔══██╗██║   ██║   MODE: EVA ┃]],
			[[┃ EX_MODE  : OFF          ██╔██╗ ██║█████╗  ██████╔╝██║   ██║   CODE: 307 ┃]],
			[[┃ DIRECTIVE: 01           ██║╚██╗██║██╔══╝  ██╔══██╗╚██╗ ██╔╝   SYNC: 100 ┃]],
			[[┃ A.T.FIELD: MAX          ██║ ╚████║███████╗██║  ██║ ╚████╔╝    LINK: OK  ┃]],
			[[┃                         ╚═╝  ╚═══╝╚══════╝╚═╝  ╚═╝  ╚═══╝               ┃]],
			[[┣━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┫]],
			[[┃              SUPER COMPUTER SYSTEM  //  MAGI CONSENSUS HUD              ┃]],
			[[┃                        ┏━━━━━━━━━━━━━━━━━━━━━━━┓                        ┃]],
			[[┃                        ┃     BALTHASAR • 2     ┃                        ┃]],
			[[┃                        ┃   ● ONLINE [MOTHER]   ┃                        ┃]],
			[[┃                        ┗━━━━━━━━━━━┳━━━━━━━━━━━┛                        ┃]],
			[[┃                     ┏━━━━━━━━━━━━━━┻━━━━━━━━━━━━━━┓                     ┃]],
			[[┃                     ┃   [ CONSENSUS : APPROVE ]   ┃                     ┃]],
			[[┃   ┏━━━━━━━━━━━━━━━━━┻━━━━━┓                 ┏━━━━━┻━━━━━━━━━━━━━━━━━┓   ┃]],
			[[┃   ┃     MELCHIOR • 1      ┃ ◄═[ N E R V ]═► ┃      CASPER • 3       ┃   ┃]],
			[[┃   ┃ ● ONLINE [SCIENTIST]  ┃  EVA-01 // RDY  ┃   ● ONLINE [WOMAN]    ┃   ┃]],
			[[┃   ┗━━━━━━━━━━━━━━━━━━━━━━━┛                 ┗━━━━━━━━━━━━━━━━━━━━━━━┛   ┃]],
			[[┃       "GOD'S IN HIS HEAVEN. ALL'S RIGHT WITH THE WORLD." // 2015        ┃]],
			[[┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛]],
			[[◢◤◢◤◢◤◢◤◢◤◢◤   CONDITION: GREEN  //  UMBILICAL CABLE: LOCKED   ◢◤◢◤◢◤◢◤◢◤◢◤]],
		}
		dashboard.section.header.opts.hl = "NervBoxBorder"

		local function nerv_button(sc, txt, cmd)
			local btn = dashboard.button(sc, txt, cmd)
			btn.opts.hl = "NervOrange"
			btn.opts.hl_shortcut = "NervGreenBanner"
			btn.opts.width = 62
			return btn
		end

		-- Set tactical NERV menu
		dashboard.section.buttons.val = {
			nerv_button("e", "▸ INITIALIZE ENTRY PLUG      // NEW BUFFER", ":ene <BAR> startinsert <CR>"),
			nerv_button("f", "▸ SCAN GEOFRONT ARCHIVES     // FIND FILE", ":Telescope find_files <CR>"),
			nerv_button("g", "▸ PATTERN BLUE TELEMETRY     // GREP ARCHIVE", ":Telescope live_grep <CR>"),
			nerv_button("t", "▸ SWITCH EVA / MAGI PALETTE  // THEMERY", ":Themery <CR>"),
			nerv_button("s", "▸ MAGI DIAGNOSTIC CONSOLE    // SYSTEM HUD", ":NervStatus <CR>"),
			nerv_button("c", "▸ CENTRAL DOGMA TERMINAL     // NVIM CONFIG", ":e ~/.config/nvim/init.lua <CR>"),
			nerv_button("q", "▸ EMERGENCY PLUG EJECT       // TERMINATE", ":qa<CR>"),
		}

		-- Set footer
		local function format_footer()
			local stats = require("lazy").stats()
			local ms = (math.floor(stats.startuptime * 100 + 0.5) / 100)
			return "◢◤ MAGI BOOT COMPLETE │ MODULES: " .. stats.loaded .. "/" .. stats.count .. " ONLINE │ SYNC TIME: " .. ms .. "ms ◢◤"
		end

		dashboard.section.footer.val = format_footer()
		dashboard.section.footer.opts.hl = "NervGreen"

		-- Dynamic vertical padding that re-centers on every resize
		local function get_padding()
			local header_lines = #dashboard.section.header.val
			local button_lines = #dashboard.section.buttons.val * 2 -- each button takes ~2 lines
			local footer_lines = 1
			local static_gaps = 4 -- gaps between sections
			local total_content = header_lines + button_lines + footer_lines + static_gaps
			local win_height = vim.fn.winheight(0)
			local pad = math.max(0, math.floor((win_height - total_content) / 2))
			return pad
		end

		dashboard.opts.layout = {
			{ type = "padding", val = get_padding },
			dashboard.section.header,
			{ type = "padding", val = 1 },
			dashboard.section.buttons,
			{ type = "padding", val = 1 },
			dashboard.section.footer,
		}

		-- Multi-color byte-exact extmark highlighter for the MAGI dashboard
		local magi_ns = vim.api.nvim_create_namespace("nerv_alpha_magi")
		local function apply_pattern(buf, lnum, line, pat, hl, plain)
			local start_idx = 1
			while true do
				local s, e = line:find(pat, start_idx, plain)
				if not s then
					break
				end
				if e <= #line then
					vim.api.nvim_buf_set_extmark(buf, magi_ns, lnum, s - 1, {
						end_col = e,
						hl_group = hl,
						priority = 200,
					})
				end
				start_idx = e + 1
			end
		end

		local function colorize_magi_dashboard(buf)
			if not buf or not vim.api.nvim_buf_is_valid(buf) then
				return
			end
			if vim.bo[buf].filetype ~= "alpha" then
				return
			end

			vim.api.nvim_buf_clear_namespace(buf, magi_ns, 0, -1)
			local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
			local logo_keys = { "FILE:", "EXTENTION:", "EX_MODE", "DIRECTIVE:", "A.T.FIELD:" }

			for i, line in ipairs(lines) do
				local lnum = i - 1

				-- Hazard chevrons
				apply_pattern(buf, lnum, line, "◢◤", "NervHazard", true)

				-- 3D NERV block logo & motto in crimson
				local is_logo_line = line:find("╚═╝", 1, true) ~= nil
				if not is_logo_line then
					for _, key in ipairs(logo_keys) do
						if line:find(key, 1, true) then
							is_logo_line = true
							break
						end
					end
				end
				if is_logo_line then
					-- Only highlight the center block-letter logo zone (between metadata labels)
					local logo_start = line:find("███", 1, true)
						or line:find("████", 1, true)
						or line:find("██╔", 1, true)
						or line:find("██║", 1, true)
						or line:find("╚═╝", 1, true)
					if logo_start then
						local logo_end = line:find("PRI :", logo_start, true)
							or line:find("MODE:", logo_start, true)
							or line:find("CODE:", logo_start, true)
							or line:find("SYNC:", logo_start, true)
							or line:find("LINK:", logo_start, true)
							or line:find("┃", logo_start, true)
						local sub_end = logo_end and (logo_end - 1) or #line
						if sub_end >= logo_start then
							vim.api.nvim_buf_set_extmark(buf, magi_ns, lnum, logo_start - 1, {
								end_col = sub_end,
								hl_group = "NervRed",
								priority = 200,
							})
						end
					end
				end

				apply_pattern(buf, lnum, line, "◄═[ N E R V ]═►", "NervRed", true)
				apply_pattern(buf, lnum, line, [["GOD'S IN HIS HEAVEN. ALL'S RIGHT WITH THE WORLD."]], "NervRed", true)

				-- MAGI cores & HUD header in cyan
				apply_pattern(buf, lnum, line, "BALTHASAR • 2", "NervCyan", true)
				apply_pattern(buf, lnum, line, "MELCHIOR • 1", "NervCyan", true)
				apply_pattern(buf, lnum, line, "CASPER • 3", "NervCyan", true)
				apply_pattern(buf, lnum, line, "SUPER COMPUTER SYSTEM  //  MAGI CONSENSUS HUD", "NervCyan", true)

				-- Nominal status indicators in neon green
				apply_pattern(buf, lnum, line, "● ONLINE", "NervGreen", true)
				apply_pattern(buf, lnum, line, "[ CONSENSUS : APPROVE ]", "NervGreen", true)
				apply_pattern(buf, lnum, line, "CONDITION: GREEN", "NervGreen", true)
				apply_pattern(buf, lnum, line, "SYNC: 100", "NervGreen", true)
				apply_pattern(buf, lnum, line, "LINK: OK", "NervGreen", true)

				-- Personality aspects & unit tags in EVA-01 violet
				apply_pattern(buf, lnum, line, "[MOTHER]", "NervPurple", true)
				apply_pattern(buf, lnum, line, "[SCIENTIST]", "NervPurple", true)
				apply_pattern(buf, lnum, line, "[WOMAN]", "NervPurple", true)
				apply_pattern(buf, lnum, line, "EVA-01 // RDY", "NervPurple", true)
				apply_pattern(buf, lnum, line, "MODE: EVA", "NervPurple", true)

				-- AT-Field / Tokyo-3 headers & priority in gold
				apply_pattern(buf, lnum, line, "T O K Y O - 3   C E N T R A L   D O G M A", "NervYellow", true)
				apply_pattern(buf, lnum, line, "PRI : AAA", "NervYellow", true)
				apply_pattern(buf, lnum, line, "A.T.FIELD: MAX", "NervYellow", true)
				apply_pattern(buf, lnum, line, "UMBILICAL CABLE: LOCKED", "NervYellow", true)
			end
		end

		-- Refresh footer when lazy finishes loading plugins
		vim.api.nvim_create_autocmd("User", {
			pattern = "LazyVimStarted",
			callback = function()
				dashboard.section.footer.val = format_footer()
				pcall(alpha.redraw)
			end,
		})

		-- Re-center when the window is resized
		vim.api.nvim_create_autocmd("VimResized", {
			callback = function()
				if vim.bo.filetype == "alpha" then
					alpha.redraw()
				end
			end,
		})

		-- Re-colorize when colorscheme switches while viewing the dashboard
		vim.api.nvim_create_autocmd("ColorScheme", {
			callback = function()
				if vim.bo.filetype == "alpha" then
					vim.schedule(function()
						colorize_magi_dashboard(vim.api.nvim_get_current_buf())
					end)
				end
			end,
		})

		-- --- HIDE CURSOR & COLORIZE MAGI HUD ON ALPHA DASHBOARD ---
		local attached_bufs = {}
		vim.api.nvim_create_autocmd("FileType", {
			pattern = "alpha",
			callback = function(args)
				local buf = args.buf
				-- Store the current guicursor setting
				local old_guicursor = vim.o.guicursor
				-- Create a fully transparent highlight group
				vim.api.nvim_set_hl(0, "AlphaHiddenCursor", { blend = 100, nocombine = true })
				-- Apply the transparent group to all cursor modes
				vim.o.guicursor = "a:AlphaHiddenCursor"

				-- Restore the original cursor when leaving the Alpha buffer
				vim.api.nvim_create_autocmd("BufLeave", {
					buffer = buf,
					callback = function()
						vim.o.guicursor = old_guicursor
					end,
				})

				-- Apply multi-color MAGI extmarks after Alpha renders
				vim.schedule(function()
					colorize_magi_dashboard(buf)
				end)

				-- Keep multi-color highlights in sync on redraws/resizes
				if not attached_bufs[buf] then
					attached_bufs[buf] = true
					vim.api.nvim_buf_attach(buf, false, {
						on_lines = function()
							vim.schedule(function()
								colorize_magi_dashboard(buf)
							end)
						end,
						on_detach = function()
							attached_bufs[buf] = nil
						end,
					})
				end
			end,
		})
		-- -----------------------------------------------------------

		-- Send config to alpha
		alpha.setup(dashboard.opts)
	end,
}
