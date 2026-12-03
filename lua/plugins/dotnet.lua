-- C# / .NET with easy-dotnet.nvim (Roslyn, run/build/watch, tests, NuGet, EF).
-- Loaded only when a C#/.NET file is opened, or on the first :Dotnet.
-- Needs the global tools: dotnet tool install -g EasyDotnet
--                         dotnet tool install -g roslyn-language-server --prerelease

local loaded = false

local function load()
	if loaded then
		return
	end
	loaded = true

	-- /etc/paths.d puts a literal "~/.dotnet/tools" in PATH, which nothing expands
	local tools = vim.fs.normalize("~/.dotnet/tools")
	if not vim.tbl_contains(vim.split(vim.env.PATH, ":"), tools) then
		vim.env.PATH = tools .. ":" .. vim.env.PATH
	end

	vim.cmd.packadd("plenary.nvim")
	vim.cmd.packadd("easy-dotnet.nvim")

	local dotnet = require("easy-dotnet")
	dotnet.setup({
		picker = "snacks",
		debugger = { auto_register_dap = false, mem_cpu_usage = false }, -- no nvim-dap for now
		auto_bootstrap_namespace = { type = "file_scoped" },
		-- defaults (<leader>r/t/d/p) clash with <leader>rn, the pickers and the clipboard
		test_runner = {
			mappings = {
				run_test_from_buffer = { lhs = "<leader>Tr", desc = "Run test under cursor" },
				run_all_tests_from_buffer = { lhs = "<leader>Tf", desc = "Run tests in file" },
				peek_stack_trace_from_buffer = { lhs = "<leader>Tp", desc = "Peek stack trace" },
				get_build_errors = { lhs = "<leader>Te", desc = "Build errors" },
				debug_test_from_buffer = { lhs = "<leader>Td", desc = "Debug test" },
			},
		},
		outdated = {
			mappings = {
				upgrade = { lhs = "<leader>xu", desc = "Upgrade package under cursor" },
				upgrade_all = { lhs = "<leader>xU", desc = "Upgrade all packages" },
			},
		},
	})

	-- easy-dotnet marks these as json5, which jsonls ignores; jsonc keeps
	-- comments allowed and the JSON LSP (with schemas) attached
	vim.filetype.add({
		filename = { ["secrets.json"] = "jsonc", ["launchSettings.json"] = "jsonc", ["appsettings.json"] = "jsonc" },
		pattern = { ["appsettings%.%a+%.json"] = "jsonc" },
	})

	local map = function(lhs, cmd, desc)
		vim.keymap.set("n", lhs, "<cmd>Dotnet " .. cmd .. "<CR>", { desc = desc })
	end
	map("<leader>xr", "run", "Run")
	map("<leader>xw", "watch", "Watch")
	map("<leader>xb", "build quickfix", "Build (quickfix)")
	map("<leader>xt", "testrunner", "Test runner")
	map("<leader>xT", "test solution", "Test solution")
	map("<leader>xn", "new", "New project / item")
	map("<leader>xa", "add package", "Add NuGet package")
	map("<leader>xo", "outdated", "Outdated packages")
	map("<leader>xs", "secrets", "User secrets")
	map("<leader>xe", "diagnostic errors", "Solution errors")
end

vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
	group = vim.api.nvim_create_augroup("dotnet_lazy", { clear = true }),
	pattern = { "*.cs", "*.csproj", "*.sln", "*.slnx", "*.razor", "*.cshtml", "Directory.*.props" },
	once = true,
	callback = load,
})

-- :Dotnet before any C# file (e.g. `:Dotnet new` in an empty folder); setup() replaces it
vim.api.nvim_create_user_command("Dotnet", function(o)
	load()
	vim.cmd("Dotnet " .. o.args)
end, { nargs = "?" })
