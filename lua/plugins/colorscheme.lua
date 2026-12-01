-- Catppuccin: Latte when macOS is light, Mocha when dark (also inside tmux).

require("catppuccin").setup({
	flavour = "auto", -- follows vim.o.background
	background = { light = "latte", dark = "mocha" },
	transparent_background = true, -- Ghostty blur shows through; popups stay solid (below)
	float = { transparent = false, solid = false },
	-- code should never look like plain text: italics for keywords/flow/params,
	-- bold for functions/types/constants
	styles = {
		comments = { "italic" },
		conditionals = { "italic" },
		loops = { "italic" },
		keywords = { "italic" },
		functions = { "bold" },
		types = { "bold" },
		booleans = { "bold" },
		numbers = {},
		strings = {},
		variables = {},
		properties = {},
		operators = {},
		miscs = {},
	},
	custom_highlights = function(c)
		local italic = { italic = true }
		local solid = { bg = c.mantle }
		local border = { fg = c.overlay0, bg = c.mantle }
		return {
			-- only the editor is transparent; popups stay solid
			NormalFloat = solid,
			FloatBorder = border,
			FloatTitle = { fg = c.blue, bg = c.mantle, bold = true },
			Pmenu = { fg = c.overlay2, bg = c.mantle },
			PmenuKind = { fg = c.blue, bg = c.mantle },
			PmenuExtra = { fg = c.text, bg = c.mantle },
			BlinkCmpMenu = { fg = c.overlay2, bg = c.mantle },
			BlinkCmpMenuBorder = border,
			BlinkCmpDoc = solid,
			BlinkCmpDocBorder = border,
			BlinkCmpSignatureHelp = solid,
			BlinkCmpSignatureHelpBorder = border,
			-- parameters (treesitter + LSP semantic tokens)
			["@variable.parameter"] = italic,
			["@lsp.type.parameter"] = italic,
			-- this / self / super
			["@variable.builtin"] = { fg = c.red, italic = true },
			-- constants and enum members
			["@constant"] = { fg = c.peach, bold = true },
			["@lsp.type.enumMember"] = { fg = c.teal, bold = true },
			["@lsp.mod.readonly"] = {},
			-- decorators / attributes / JSX tags
			["@attribute"] = { fg = c.yellow, italic = true },
			["@tag.attribute"] = { fg = c.yellow, italic = true },
			["@tag"] = { fg = c.mauve, bold = true },
			["@tag.builtin"] = { fg = c.blue },
			-- module / namespace names
			["@module"] = { fg = c.lavender, italic = true },
			["@lsp.type.namespace"] = { fg = c.lavender, italic = true },
		}
	end,
})

-- Ask macOS for the current appearance (works the same inside and outside tmux)
local function system_background(cb)
	if vim.fn.has("mac") == 0 then
		return cb(nil)
	end
	vim.system({ "defaults", "read", "-g", "AppleInterfaceStyle" }, { text = true }, function(res)
		cb((res.stdout or ""):match("Dark") and "dark" or "light")
	end)
end

local function apply(bg)
	if bg and vim.o.background ~= bg then
		vim.o.background = bg
	end
	if not (vim.g.colors_name or ""):match("^catppuccin") or bg then
		vim.cmd.colorscheme("catppuccin")
	end
end

-- startup: wait briefly for the answer so there is no flash of the wrong theme
local done, startup_bg = false, nil
system_background(function(bg)
	startup_bg, done = bg, true
end)
vim.wait(300, function()
	return done
end, 10)
apply(startup_bg)

-- re-check whenever Neovim regains focus (e.g. after macOS switched at sunset)
vim.api.nvim_create_autocmd("FocusGained", {
	group = vim.api.nvim_create_augroup("auto_background", { clear = true }),
	callback = function()
		system_background(vim.schedule_wrap(function(bg)
			if bg and bg ~= vim.o.background then
				apply(bg)
			end
		end))
	end,
})
