-- All plugins are managed by the built-in vim.pack (Neovim >= 0.12).
-- Versions are pinned in nvim-pack-lock.json. Update with :lua vim.pack.update()

local gh = function(repo)
	return "https://github.com/" .. repo
end

-- Hooks must exist before vim.pack.add so they run on first install too
vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if name == "nvim-treesitter" and kind ~= "delete" then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
		end
	end,
})

vim.pack.add({
	-- colorscheme
	{ src = gh("catppuccin/nvim"), name = "catppuccin" },

	-- core libs / ui
	{ src = gh("nvim-mini/mini.nvim"), version = "stable" },
	gh("folke/snacks.nvim"),
	gh("b0o/incline.nvim"),
	gh("MeanderingProgrammer/render-markdown.nvim"),

	-- treesitter
	gh("nvim-treesitter/nvim-treesitter"),
	gh("windwp/nvim-ts-autotag"),

	-- git
	gh("lewis6991/gitsigns.nvim"),

	-- lsp
	gh("neovim/nvim-lspconfig"),
	gh("mason-org/mason.nvim"),
	gh("folke/lazydev.nvim"),

	-- completion (stable v1: prebuilt fuzzy binary, no cargo builds)
	gh("rafamadriz/friendly-snippets"),
	{ src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },

	-- formatting
	gh("stevearc/conform.nvim"),

	-- sql
	gh("tpope/vim-dadbod"),
	gh("kristijanhusak/vim-dadbod-ui"),
	gh("kristijanhusak/vim-dadbod-completion"),
}, { confirm = false })

-- Installed but not loaded at startup; each one loads only where it is needed
vim.pack.add({
	-- C#/.NET: only on C# files (see plugins/dotnet.lua)
	gh("nvim-lua/plenary.nvim"),
	gh("GustavEikaas/easy-dotnet.nvim"),
	-- ArkType: only loaded in projects that depend on arktype (see plugins/arktype.lua)
	{ src = gh("arktypeio/arktype"), name = "arktype.nvim" },
}, { confirm = false, load = function() end })

require("plugins.colorscheme")
require("plugins.ui")
require("plugins.editor")
require("plugins.treesitter")
require("plugins.git")
require("plugins.completion")
require("plugins.format")
require("plugins.sql")
require("plugins.dotnet")
require("plugins.arktype")
