-- ArkType (arktype.nvim): highlighting inside type strings and `os` kept out
-- of vtsls auto-imports. Installed in plugins/init.lua but only loaded when a
-- JS/TS file belongs to a project whose package.json depends on arktype.
-- Its error "lens" stays off: diagnostics keep our own virtual_text.

local loaded = false
local cache = {} -- package.json path -> depends on arktype?

local function uses_arktype(file)
	local pkg = vim.fs.find("package.json", { upward = true, path = vim.fs.dirname(file), stop = vim.env.HOME })[1]
	if not pkg then return false end
	if cache[pkg] == nil then
		local ok, lines = pcall(vim.fn.readfile, pkg)
		cache[pkg] = ok and table.concat(lines, "\n"):find('"arktype"%s*:') ~= nil
	end
	return cache[pkg]
end

local function load()
	if loaded then return end
	loaded = true
	vim.cmd.packadd("arktype.nvim")
	local dir = vim.fn.stdpath("data") .. "/site/pack/core/opt/arktype.nvim/ark/neovim"
	vim.opt.rtp:append(dir)
	-- Neovim resets its query cache on OptionSet, which does not fire inside
	-- this autocmd: clear it so TS queries loaded earlier pick up the injection
	pcall(function() vim.treesitter.query.get:clear() end)
	require("arktype").setup({ diagnostics = false, lsp = true })
end

vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
	group = vim.api.nvim_create_augroup("arktype_lazy", { clear = true }),
	pattern = { "*.ts", "*.tsx", "*.mts", "*.cts", "*.js", "*.jsx", "*.mjs", "*.vue", "*.svelte", "*.astro" },
	callback = function(args)
		if uses_arktype(vim.fn.fnamemodify(args.file, ":p")) then
			load()
			return true -- loaded: drop this autocmd
		end
	end,
})
