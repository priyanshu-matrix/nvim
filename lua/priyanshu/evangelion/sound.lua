local M = {}

local luv = vim.uv or vim.loop

M.enabled = true

local sound_dir = vim.fn.stdpath("config") .. "/sounds/magi"
local active_handles = {}

function M.stop_all()
	for handle, _ in pairs(active_handles) do
		active_handles[handle] = nil
		if handle and not handle:is_closing() then
			pcall(function()
				handle:kill("sigterm")
			end)
			pcall(function()
				handle:close()
			end)
		end
	end
end

function M.play(name, volume)
	if not M.enabled then
		return
	end
	if #vim.api.nvim_list_uis() == 0 then
		return
	end
	if vim.fn.executable("afplay") ~= 1 then
		return
	end

	local path = sound_dir .. "/" .. name .. ".wav"
	if not luv.fs_stat(path) then
		return
	end

	local vol = tostring(volume or 0.45)
	local handle
	handle = luv.spawn("afplay", {
		args = { "-v", vol, path },
		stdio = { nil, nil, nil },
	}, function()
		if handle then
			active_handles[handle] = nil
			if not handle:is_closing() then
				handle:close()
			end
		end
	end)

	if handle then
		active_handles[handle] = true
	end
end

function M.toggle()
	M.enabled = not M.enabled
	if not M.enabled then
		M.stop_all()
	end
	vim.notify(M.enabled and "MAGI Audio: ON" or "MAGI Audio: OFF", vim.log.levels.INFO, { title = "NERV // AUDIO" })
end

return M
