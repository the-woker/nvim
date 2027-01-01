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
local function get_program()
	local cwd = vim.fn.getcwd()

	-- 1. Prefer local debug builds in ./build/ (e.g., CMake -DCMAKE_BUILD_TYPE=Debug)
	local build_dir = cwd .. "/build"
	if vim.fn.isdirectory(build_dir) == 1 then
		local bins = vim.fn.glob(build_dir .. "/*", false, true)
		bins = vim.tbl_filter(function(path)
			return vim.fn.executable(path) == 1
				and vim.fn.isdirectory(path) == 0
				and not path:match("%.so")
				and not path:match("%.a$")
		end, bins)
		if #bins == 1 then
			return bins[1]
		end
	end

	-- 2. Fallback to Nix result/bin if no local debug build exists
	local result_bin = cwd .. "/result/bin"
	if vim.fn.isdirectory(result_bin) == 1 then
		local bins = vim.fn.glob(result_bin .. "/*", false, true)
		bins = vim.tbl_filter(function(path)
			return vim.fn.executable(path) == 1 and vim.fn.isdirectory(path) == 0
		end, bins)
		if #bins == 1 then
			return vim.uv.fs_realpath(bins[1]) or bins[1]
		end
	end

	-- 3. Prompt manually if multiple or zero binaries are found
	return vim.fn.input("Path to executable: ", cwd .. "/", "file")
end

dap.adapters.gdb = function(cb, config)
	local args = {
		"--interpreter=dap",
		"--eval-command",
		"set print pretty on",
		"--eval-command",
		"set basenames-may-differ on",
	}

	local prog = type(config.program) == "string" and config.program or get_program()
	if prog and vim.fn.executable(prog) == 1 then
		local out = vim.fn.system({ "gdb", "-batch", "-ex", "info sources", prog })
		local nix_build_dir = out:match("(/build/[^/]+%-source)")
		if nix_build_dir then
			table.insert(args, "--eval-command")
			table.insert(args, "set substitute-path " .. nix_build_dir .. " " .. vim.fn.getcwd())
		end
	end

	cb({
		type = "executable",
		command = "gdb",
		args = args,
	})
end

dap.configurations.c = {
	{
		name = "Launch executable",
		type = "gdb",
		request = "launch",
		program = get_program,
		args = function()
			local input = vim.fn.input("Args (leave empty for none): ")
			return vim.split(input, " ", { trimempty = true })
		end,
		cwd = "${workspaceFolder}",
		stopAtBeginningOfMainSubprogram = true,
	},
}

-- Reuse the exact same configuration for C++
dap.configurations.cpp = dap.configurations.c
