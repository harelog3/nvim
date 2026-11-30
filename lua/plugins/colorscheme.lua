-- tokyodark (dark only). Ghostty and tmux use the same palette.

require("tokyodark").setup({
	transparent_background = false,
	gamma = 1.00,
	terminal_colors = true,
	-- code should never look like plain text: italics for keywords/params,
	-- bold for functions/types/constants
	styles = {
		comments = { italic = true },
		keywords = { italic = true },
		identifiers = {},
		functions = { bold = true },
		variables = {},
	},
	custom_highlights = function(_, p)
		return {
			-- types
			Type = { fg = p.blue, bold = true },
			["@type"] = { fg = p.blue, bold = true },
			["@type.builtin"] = { fg = p.blue, italic = true },
			["@lsp.type.type"] = { fg = p.blue, bold = true },
			["@lsp.type.class"] = { fg = p.blue, bold = true },
			["@lsp.type.interface"] = { fg = p.blue, bold = true },
			["@lsp.type.struct"] = { fg = p.blue, bold = true },
			-- parameters (treesitter + LSP semantic tokens)
			["@variable.parameter"] = { fg = p.fg, italic = true },
			["@lsp.type.parameter"] = { fg = p.fg, italic = true },
			-- this / self / super
			["@variable.builtin"] = { fg = p.red, italic = true },
			-- constants, booleans and enum members
			["@constant"] = { fg = p.orange, bold = true },
			["@lsp.type.enumMember"] = { fg = p.cyan, bold = true },
			["@lsp.mod.readonly"] = {},
			Boolean = { fg = p.orange, bold = true },
			-- decorators / attributes / JSX tags
			["@attribute"] = { fg = p.yellow, italic = true },
			["@tag.attribute"] = { fg = p.yellow, italic = true },
			["@tag"] = { fg = p.purple, bold = true },
			["@tag.builtin"] = { fg = p.blue },
			-- module / namespace names
			["@module"] = { fg = p.yellow, italic = true },
			["@lsp.type.namespace"] = { fg = p.yellow, italic = true },
		}
	end,
})

vim.cmd.colorscheme("tokyodark")
