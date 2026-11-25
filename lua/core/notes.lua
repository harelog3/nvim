-- Quick learning notes: <leader>nn asks for a title and opens
-- ~/Documents/learning/notes/<slug>.md in a floating window.
-- Closing the window (q, :q, leaving it) saves the note.

local M = {}

M.dir = vim.fs.normalize("~/Documents/learning/notes")

local accents = {
	["á"] = "a", ["é"] = "e", ["í"] = "i", ["ó"] = "o", ["ú"] = "u", ["ü"] = "u", ["ñ"] = "n",
	["Á"] = "a", ["É"] = "e", ["Í"] = "i", ["Ó"] = "o", ["Ú"] = "u", ["Ü"] = "u", ["Ñ"] = "n",
}

-- "Required con enums (¿por qué?)" -> "required-con-enums-por-que"
function M.slug(title)
	local s = title
	for from, to in pairs(accents) do
		s = s:gsub(from, to)
	end
	s = s:lower():gsub("[^%w%s-]", ""):gsub("[%s-]+", "-"):gsub("^-+", ""):gsub("-+$", "")
	return s
end

local function save(buf)
	if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].modified then
		vim.api.nvim_buf_call(buf, function()
			vim.cmd("silent! update")
		end)
	end
end

function M.open(title)
	local slug = M.slug(title or "")
	if slug == "" then
		return
	end
	vim.fn.mkdir(M.dir, "p")
	local path = M.dir .. "/" .. slug .. ".md"
	local is_new = vim.uv.fs_stat(path) == nil
	if is_new then
		vim.fn.writefile({ "# " .. vim.trim(title), "", "_" .. os.date("%Y-%m-%d") .. "_", "", "" }, path)
	end

	local buf = vim.fn.bufadd(path)
	vim.fn.bufload(buf)
	vim.bo[buf].buflisted = true
	if vim.bo[buf].filetype == "" then
		vim.bo[buf].filetype = "markdown"
	end

	local win = Snacks.win({
		buf = buf,
		width = 0.6,
		height = 0.6,
		border = "rounded",
		title = " " .. slug .. ".md ",
		title_pos = "center",
		footer = " q: save and close ",
		footer_pos = "center",
		wo = { wrap = true, linebreak = true, spell = false, number = false, relativenumber = false, signcolumn = "no" },
		keys = {
			q = function(self)
				save(buf)
				self:close()
			end,
		},
		on_close = function()
			save(buf)
		end,
	})

	-- also save when jumping out of the float some other way
	vim.api.nvim_create_autocmd("WinLeave", {
		buffer = buf,
		callback = function()
			save(buf)
		end,
	})

	local last = vim.api.nvim_buf_line_count(buf)
	vim.api.nvim_win_set_cursor(win.win, { last, 0 })
	vim.cmd.startinsert({ bang = true })
	return win
end

function M.new()
	Snacks.input({ prompt = "Note title" }, function(title)
		if title and vim.trim(title) ~= "" then
			M.open(title)
		end
	end)
end

function M.find()
	Snacks.picker.files({ cwd = M.dir, title = "Notes" })
end

function M.grep()
	Snacks.picker.grep({ cwd = M.dir, title = "Grep notes" })
end

return M
