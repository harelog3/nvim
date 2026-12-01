-- Rosé Pine: Dawn when macOS is light, Main when dark (also inside tmux).

require("rose-pine").setup({
	variant = "auto", -- follows vim.o.background
	dark_variant = "main",
	styles = { bold = true, italic = true, transparency = true },
	-- code should never look like plain text: italics for keywords/flow/params,
	-- bold for functions/types/constants
	highlight_groups = {
		-- only the editor is transparent (Ghostty blur); popups stay solid
		NormalFloat = { bg = "surface" },
		FloatBorder = { fg = "muted", bg = "surface" },
		FloatTitle = { fg = "foam", bg = "surface", bold = true },
		Pmenu = { fg = "subtle", bg = "surface" },
		PmenuKind = { fg = "foam", bg = "surface" },
		PmenuExtra = { fg = "text", bg = "surface" },
		BlinkCmpMenu = { fg = "subtle", bg = "surface" },
		BlinkCmpMenuBorder = { fg = "muted", bg = "surface" },
		BlinkCmpDoc = { bg = "surface" },
		BlinkCmpDocBorder = { fg = "muted", bg = "surface" },
		BlinkCmpSignatureHelp = { bg = "surface" },
		BlinkCmpSignatureHelpBorder = { fg = "muted", bg = "surface" },
		Comment = { italic = true },
		Keyword = { italic = true },
		Conditional = { italic = true },
		Repeat = { italic = true },
		["@keyword"] = { italic = true },
		["@keyword.conditional"] = { italic = true },
		["@keyword.repeat"] = { italic = true },
		["@keyword.return"] = { italic = true },
		["@keyword.import"] = { italic = true },
		["@keyword.function"] = { italic = true },
		Function = { bold = true },
		["@function"] = { bold = true },
		["@function.call"] = { bold = true },
		["@function.method"] = { bold = true },
		["@function.method.call"] = { bold = true },
		Type = { bold = true },
		["@type"] = { bold = true },
		["@type.builtin"] = { bold = true },
		Boolean = { bold = true },
		["@boolean"] = { bold = true },
		-- parameters (treesitter + LSP semantic tokens)
		["@variable.parameter"] = { italic = true },
		["@lsp.type.parameter"] = { italic = true },
		-- this / self / super
		["@variable.builtin"] = { fg = "love", italic = true },
		-- constants and enum members
		["@constant"] = { fg = "gold", bold = true },
		["@lsp.type.enumMember"] = { fg = "foam", bold = true },
		-- decorators / attributes / JSX tags
		["@attribute"] = { fg = "gold", italic = true },
		["@tag.attribute"] = { fg = "gold", italic = true },
		["@tag"] = { fg = "iris", bold = true },
		["@tag.builtin"] = { fg = "foam" },
		-- module / namespace names
		["@module"] = { fg = "iris", italic = true },
		["@lsp.type.namespace"] = { fg = "iris", italic = true },
	},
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
	if not (vim.g.colors_name or ""):match("^rose%-pine") or bg then
		vim.cmd.colorscheme("rose-pine")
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
