-- Catppuccin: Latte when macOS is light, Mocha when dark (also inside tmux).

require("catppuccin").setup({
	flavour = "auto", -- follows vim.o.background
	background = { light = "latte", dark = "mocha" },
	transparent_background = false,
	styles = {
		comments = { "italic" },
		conditionals = { "italic" },
		loops = { "italic" },
		functions = { "bold" },
		keywords = { "italic" },
		booleans = { "bold" },
		types = { "bold" },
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
