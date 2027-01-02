local M = {}

local function in_wezterm()
	return vim.env.WEZTERM_PANE ~= nil or vim.env.TERM_PROGRAM == "WezTerm"
end

local function set_is_nvim(active)
	if not in_wezterm() or #vim.api.nvim_list_uis() == 0 then
		return
	end

	local encoded = active and "MQ==" or "MA=="
	local seq = string.format("\27]1337;SetUserVar=IS_NVIM=%s\7", encoded)
	if vim.env.TMUX then
		seq = "\27Ptmux;\27" .. seq .. "\27\\"
	end

	if vim.api.nvim_ui_send then
		vim.api.nvim_ui_send(seq)
	else
		pcall(vim.fn.chansend, vim.v.stderr, seq)
	end
end

function M.setup()
	local group = vim.api.nvim_create_augroup("WezTermFontSync", { clear = true })

	vim.api.nvim_create_autocmd({ "UIEnter", "VimResume" }, {
		group = group,
		callback = function()
			set_is_nvim(true)
		end,
	})

	vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
		group = group,
		callback = function()
			set_is_nvim(false)
		end,
	})

	set_is_nvim(true)
end

return M
