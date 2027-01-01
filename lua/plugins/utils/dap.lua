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

local function get_program()
	local cwd = vim.fn.getcwd()

	-- 1. Prefer local CMake/Meson debug builds in ./build/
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

	return vim.fn.input("Path to executable: ", cwd .. "/", "file")
end

dap.configurations.c = {
	{
		name = "Launch executable",
		type = "gdb",
		request = "launch",
		program = get_program,
		args = function()
			local input = vim.fn.input("Args (optional): ")
			return vim.split(input, " ", { trimempty = true })
		end,
		cwd = "${workspaceFolder}",
		stopAtBeginningOfMainSubprogram = true,
	},
}
