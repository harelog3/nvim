-- SQL with vim-dadbod (+ UI + completion). Works with sqlite, postgres, mysql...
--
-- Connections: per project in .nvim.lua (loaded thanks to 'exrc'):
--     vim.g.dbs = {
--       { name = "dev", url = "sqlite:" .. vim.fn.getcwd() .. "/dev.db" },
--       -- docker compose postgres:
--       -- { name = "app", url = "postgres://app:app@localhost:5432/app" },
--     }
-- or add them from the UI with <leader>D then "A".
--
-- Any .sql file is connected to the first entry of vim.g.dbs, so completion
-- knows your tables/columns and <leader>S runs there (whole file or selection).
-- Postgres needs the psql client: brew install libpq

-- libpq is keg-only; make psql visible even if the shell PATH doesn't have it
local libpq = "/opt/homebrew/opt/libpq/bin"
if vim.fn.executable("psql") == 0 and vim.uv.fs_stat(libpq) then
	vim.env.PATH = libpq .. ":" .. vim.env.PATH
end

vim.g.db_ui_use_nerd_fonts = 1
vim.g.db_ui_show_database_icon = 1
vim.g.db_ui_win_position = "right"
vim.g.db_ui_winwidth = 40
vim.g.db_ui_auto_execute_table_helpers = 1
vim.g.db_ui_execute_on_save = 0
vim.g.db_ui_save_location = vim.fn.stdpath("data") .. "/db_ui"
-- no "Connecting to db..." echo: with cmdheight=0 it causes a hit-enter prompt
vim.g.vim_dadbod_completion_disable_notifications = 1

vim.keymap.set("n", "<leader>D", "<cmd>DBUIToggle<CR>", { desc = "Database UI" })

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("sql_buffers", { clear = true }),
	pattern = { "sql", "mysql", "plsql" },
	callback = function(args)
		vim.keymap.set(
			{ "n", "x" },
			"<leader>S",
			"<Plug>(DBUI_ExecuteQuery)",
			{ buffer = args.buf, desc = "Run query" }
		)
		vim.bo[args.buf].shiftwidth = 2
		local first = vim.g.dbs and vim.g.dbs[1]
		if vim.b[args.buf].db == nil and first and first.url then
			vim.b[args.buf].db = first.url
		end
	end,
})
