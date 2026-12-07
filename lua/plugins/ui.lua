---------------------------------------------------------------------------
-- Icons (mini.icons defaults, also used by pickers, explorer and blink)
---------------------------------------------------------------------------
require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()

---------------------------------------------------------------------------
-- Floating filename per window (top right)
---------------------------------------------------------------------------
require("incline").setup({
	window = {
		padding = 0,
		margin = { horizontal = 1, vertical = 1 },
	},
	hide = { cursorline = true },
	render = function(props)
		local path = vim.api.nvim_buf_get_name(props.buf)
		local filename = vim.fn.fnamemodify(path, ":t")
		if filename == "" then
			filename = "[No Name]"
		end
		local icon, icon_hl = MiniIcons.get("file", filename)
		return {
			" ",
			{ icon, group = icon_hl },
			" ",
			{ filename, gui = props.focused and "bold" or nil, group = props.focused and "Normal" or "Comment" },
			vim.bo[props.buf].modified and { " ●", group = "DiagnosticWarn" } or "",
			" ",
		}
	end,
})

---------------------------------------------------------------------------
-- Snacks: picker, notifier, indent, lazygit, dashboard...
---------------------------------------------------------------------------
local Snacks = require("snacks")

Snacks.setup({
	bigfile = { enabled = true },
	image = { enabled = true },
	input = { enabled = true },
	notifier = { enabled = true },
	scroll = { enabled = true },
	words = { enabled = true },
	lazygit = { enabled = true },
	explorer = { enabled = true, replace_netrw = true },

	indent = {
		enabled = true,
		indent = { enabled = false },
		animate = { enabled = false },
		chunk = {
			enabled = true,
			char = {
				horizontal = "─",
				vertical = "│",
				corner_top = "╭",
				corner_bottom = "╰",
				arrow = "─",
			},
		},
	},

	dashboard = {
		enabled = true,
		preset = {
			keys = {
				{ icon = " ", key = "f", desc = "Find file", action = ":lua Snacks.picker.smart()" },
				{ icon = " ", key = "g", desc = "Grep", action = ":lua Snacks.picker.grep()" },
				{ icon = " ", key = "r", desc = "Recent", action = ":lua Snacks.picker.recent()" },
				{ icon = " ", key = "e", desc = "Explorer", action = ":lua Snacks.explorer()" },
				{
					icon = " ",
					key = "c",
					desc = "Config",
					action = ":lua Snacks.picker.files({ cwd = vim.fn.stdpath('config') })",
				},
				{ icon = " ", key = "q", desc = "Quit", action = ":qa" },
			},
		},
		sections = {
			{ section = "header" },
			{ section = "keys", gap = 1, padding = 1 },
		},
	},

	picker = {
		enabled = true,
		layout = { preset = "telescope" },
		win = {
			input = {
				keys = {
					["<Esc>"] = { "close", mode = { "i", "n" } },
				},
			},
		},
		sources = {
			-- AI agent folders stay out of search (the explorer still shows them)
			grep = { hidden = false, ignored = false, exclude = { ".claude", ".agents" } },
			files = { hidden = true, exclude = { ".claude", ".agents" } },

			-- Minimal file tree: a dim ▸/▾ in place of
			-- folder icons, plain folder names, indentation without guide lines.
			explorer = {
				hidden = true,
				ignored = true,
				diagnostics = false,
				auto_close = false,
				layout = {
					auto_hide = { "input" }, -- just the tree; `/` shows the filter
					layout = { position = "right", width = 60, min_width = 45 },
				},
				icons = {
					tree = { vertical = "  ", middle = "  ", last = "  " },
					-- git status as letters on the right; ignored files are only dimmed
					git = {
						modified = "M",
						added = "A",
						deleted = "D",
						renamed = "R",
						copied = "C",
						untracked = "U",
						ignored = "",
						staged = "●",
						unmerged = "!",
					},
				},
				format = function(item, picker)
					local ret = Snacks.picker.format.file(item, picker)
					if item.dir then
						for _, seg in ipairs(ret) do
							if seg.virtual then -- the icon segment
								seg[1], seg[2] = item.open and "▾ " or "▸ ", "SnacksPickerTree"
								break
							end
						end
					end
					return ret
				end,
				win = { list = { keys = { ["o"] = "confirm" } } },
			},
		},
	},
})

-- explorer colors follow the theme (re-applied on light/dark switch)
local function explorer_hl()
	vim.api.nvim_set_hl(0, "SnacksPickerDirectory", { link = "Normal" })
	vim.api.nvim_set_hl(0, "SnacksPickerTree", { link = "Comment" })
	vim.api.nvim_set_hl(0, "SnacksPickerPathIgnored", { link = "Comment" })
end
explorer_hl()
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("explorer_hl", { clear = true }),
	callback = explorer_hl,
})

-- Explorer (sidebar on the right)
vim.keymap.set("n", "<leader>e", function()
	Snacks.explorer()
end, { desc = "Explorer" })
vim.keymap.set("n", "<leader>pv", function()
	Snacks.explorer()
end, { desc = "Explorer" })

-- Pickers (<leader>t…)
local map = function(lhs, rhs, desc)
	vim.keymap.set("n", lhs, rhs, { desc = desc })
end
local P = function(name, o)
	return function()
		Snacks.picker[name](o)
	end
end

map("<leader>th", P("files"), "Files")
map("<leader>tf", P("smart"), "Smart find (recent + files)")
map("<leader>ts", P("grep"), "Grep")
map("<leader>tw", P("grep_word"), "Grep word / selection")
vim.keymap.set("x", "<leader>tw", P("grep_word"), { desc = "Grep selection" })
map("<leader>tr", P("recent"), "Recent files")
map("<leader>tb", P("buffers"), "Buffers")
map("<leader>td", P("diagnostics"), "Diagnostics")
map("<leader>tD", P("diagnostics_buffer"), "Buffer diagnostics")
map("<leader>tc", P("files", { cwd = vim.fn.stdpath("config") }), "Config files")
map("<leader>tg", P("git_status"), "Git status")
map("<leader>tk", P("keymaps"), "Keymaps")
map("<leader>tH", P("help"), "Help")
map("<leader>tt", P("grep", { search = "TODO|FIXME|HACK|NOTE", regex = true }), "TODOs")
map("<leader>t.", P("resume"), "Resume last picker")
map("<leader>tl", P("lsp_symbols"), "Document symbols")
map("<leader>tL", P("lsp_workspace_symbols"), "Workspace symbols")

map("<leader>nh", function()
	Snacks.notifier.show_history()
end, "Notification history")

-- Integrated terminal. A count picks another one (2<leader>ot).
-- From inside: <Esc><Esc>, then <leader>ot or q to hide it.
local function toggle_terminal()
	local info = vim.b.snacks_terminal
	if info and info.cmd then
		return -- lazygit & co. run on Snacks.terminal too: leave them alone
	end
	if info then
		-- hide the one we are in (toggle() would look for number 1)
		local buf = vim.api.nvim_get_current_buf()
		for _, term in ipairs(Snacks.terminal.list()) do
			if term.buf == buf then
				return term:hide()
			end
		end
	end
	-- options go here, not in setup(): those would also apply to lazygit
	Snacks.terminal.toggle(nil, {
		win = {
			position = "bottom",
			height = 0.3,
			-- Snacks' own double <Esc> only leaves terminal mode on the next key
			keys = { term_normal = { "<Esc><Esc>", "<C-\\><C-n>", mode = "t", desc = "Normal mode" } },
		},
	})
end
map("<leader>ot", toggle_terminal, "Open / hide terminal")

-- Learning notes (~/Documents/learning/notes)
local notes = function(fn)
	return function()
		require("core.notes")[fn]()
	end
end
map("<leader>nn", notes("new"), "New note")
map("<leader>nf", notes("find"), "Find notes")
map("<leader>ns", notes("grep"), "Grep notes")

---------------------------------------------------------------------------
-- Markdown
---------------------------------------------------------------------------
require("render-markdown").setup({
	completions = { blink = { enabled = true } },
})
