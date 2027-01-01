vim.pack.add({
	{ src = "https://github.com/nvim-neotest/nvim-nio", name = "nio" },
	{ src = "https://github.com/mfussenegger/nvim-dap", name = "dap" },
	{ src = "https://github.com/rcarriga/nvim-dap-ui", name = "dap-ui" },
})

local dap = require("dap")
local dapui = require("dapui")

dapui.setup()

-- Automatically open/close the debug UI when a session starts or ends
dap.listeners.before.attach.dapui_config = function()
	dapui.open()
end
dap.listeners.before.launch.dapui_config = function()
	dapui.open()
end
dap.listeners.before.event_terminated.dapui_config = function()
	dapui.close()
end
dap.listeners.before.event_exited.dapui_config = function()
	dapui.close()
end

-- Use native GDB 14+ DAP support (provided by gdb in flake.nix)
dap.adapters.gdb = {
	type = "executable",
	command = "gdb",
	args = {
		"--interpreter=dap",
		"--eval-command",
		"set print pretty on",
		"--eval-command",
		"set substitute-path /build/source " .. vim.fn.getcwd(),
	},
}
dap.configurations.c = {
	{
		name = "Launch executable",
		type = "gdb",
		request = "launch",
		program = function()
			local cwd = vim.fn.getcwd()
			local result_bin = cwd .. "/result/bin"

			-- Check if result/bin exists
			if vim.fn.isdirectory(result_bin) == 1 then
				local bins = vim.fn.glob(result_bin .. "/*", false, true)
				-- Filter to only executable files
				bins = vim.tbl_filter(function(path)
					return vim.fn.executable(path) == 1 and vim.fn.isdirectory(path) == 0
				end, bins)

				-- Auto-select if there is exactly 1 binary
				if #bins == 1 then
					return bins[1]
				-- Use vim.ui.select (Telescope dropdown via your ui-select extension) if multiple exist
				elseif #bins > 1 then
					return coroutine.create(function(dap_run_co)
						vim.ui.select(bins, { prompt = "Select binary in result/bin:" }, function(choice)
							coroutine.resume(dap_run_co, choice)
						end)
					end)
				end
			end

			-- Fallback if result/bin doesn't exist or is empty
			return vim.fn.input("Path to executable: ", cwd .. "/", "file")
		end,
		cwd = "${workspaceFolder}",
		stopAtBeginningOfMainSubprogram = false,
	},
}
