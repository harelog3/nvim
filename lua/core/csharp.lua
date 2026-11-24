-- New C# files inside a project start with the namespace and a class named
-- after the file (like Rider / Visual Studio). Change `class` to whatever you need.
--
-- namespace = RootNamespace (csproj > Directory.Build.props > project name)
--           + folders between the .csproj and the file
-- Skipped for files outside a project (file-based apps), Program.cs, etc.

local skip_names = { ["Program.cs"] = true, ["GlobalUsings.cs"] = true, ["AssemblyInfo.cs"] = true }

-- a valid C# identifier per segment: my-api -> my_api, 2024 -> _2024
local function sanitize(segment)
	segment = segment:gsub("[^%w_]", "_")
	if segment:match("^%d") then
		segment = "_" .. segment
	end
	return segment
end

local function read(path)
	local f = io.open(path, "r")
	if not f then
		return nil
	end
	local content = f:read("*a")
	f:close()
	return content
end

local function root_namespace(csproj)
	local value = (read(csproj) or ""):match("<RootNamespace>%s*(.-)%s*</RootNamespace>")
	if not value or value == "" then
		local props = vim.fs.find("Directory.Build.props", { path = vim.fs.dirname(csproj), upward = true })[1]
		value = props and (read(props) or ""):match("<RootNamespace>%s*(.-)%s*</RootNamespace>")
		if value and value:find("%$%(") then
			value = nil -- computed by MSBuild, can't resolve here
		end
	end
	if not value or value == "" then
		value = vim.fn.fnamemodify(csproj, ":t:r")
	end
	return table.concat(vim.tbl_map(sanitize, vim.split(value, ".", { plain = true })), ".")
end

local function namespace_for(file)
	local dir = vim.fs.dirname(file)
	local csproj = vim.fs.find(function(name)
		return name:match("%.csproj$") ~= nil
	end, { path = dir, upward = true, type = "file" })[1]
	if not csproj then
		return nil
	end
	local parts = { root_namespace(csproj) }
	local rel = vim.fs.relpath(vim.fs.dirname(csproj), dir)
	if rel and rel ~= "." then
		for _, segment in ipairs(vim.split(rel, "/", { plain = true })) do
			if segment == "bin" or segment == "obj" then
				return nil
			end
			parts[#parts + 1] = sanitize(segment)
		end
	end
	return table.concat(parts, ".")
end

local function is_empty(buf)
	local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
	return #lines == 0 or (#lines == 1 and lines[1] == "")
end

vim.api.nvim_create_autocmd({ "BufNewFile", "BufReadPost" }, {
	group = vim.api.nvim_create_augroup("csharp_template", { clear = true }),
	pattern = "*.cs",
	callback = function(args)
		local file = vim.fs.normalize(vim.fn.fnamemodify(args.file, ":p"))
		local name = vim.fs.basename(file)
		if skip_names[name] or not is_empty(args.buf) then
			return
		end
		local ns = namespace_for(file)
		if not ns then
			return
		end
		local class = sanitize(vim.fn.fnamemodify(name, ":r"))
		vim.api.nvim_buf_set_lines(args.buf, 0, -1, false, {
			"namespace " .. ns .. ";",
			"",
			"public class " .. class,
			"{",
			"    ",
			"}",
		})
		vim.schedule(function()
			if vim.api.nvim_get_current_buf() == args.buf then
				vim.api.nvim_win_set_cursor(0, { 5, 4 })
				vim.cmd.startinsert({ bang = true })
			end
		end)
	end,
})
