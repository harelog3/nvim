# Neovim config

A small Neovim setup built on the native plugin manager (`vim.pack`). It targets TypeScript/Node, Go, C#/.NET, Svelte/Solid (plus ArkType) and SQL (SQLite first).

Theme: **Catppuccin** (Latte in light mode, Mocha in dark mode). It switches between light and dark with the macOS appearance, checked at startup and whenever Neovim regains focus, so it also works inside tmux. The statusline is custom and uses no plugin.

## Requirements

| Tool | Why |
| --- | --- |
| Neovim **≥ 0.12** | `vim.pack`, `vim.lsp.config` |
| git, curl | plugins, blink prebuilt binary |
| [ripgrep](https://github.com/BurntSushi/ripgrep), [fd](https://github.com/sharkdp/fd) | pickers |
| [tree-sitter CLI](https://github.com/tree-sitter/tree-sitter) + a C compiler | parsers (nvim-treesitter `main`) |
| A [Nerd Font](https://www.nerdfonts.com/) | icons |
| node (and optionally bun) | JS/TS language servers, prettier |
| go | gopls, goimports |
| .NET SDK + `EasyDotnet` and `roslyn-language-server` global tools | C# (see below) |
| sqlite3 | SQL with dadbod |
| [lazygit](https://github.com/jesseduffield/lazygit) | `<leader>gg` |

On macOS: `brew install neovim ripgrep fd tree-sitter lazygit sqlite go node`

Language servers and formatters are installed by **Mason** on first start (see `lua/lsp/mason.lua`). Restart Neovim once they finish installing.

## Install

```bash
mv ~/.config/nvim{,.bak}                 # optional backup
git clone https://github.com/harelog3/nvim.git ~/.config/nvim
nvim                                      # installs plugins, parsers and tools
```

Plugin versions are pinned in `nvim-pack-lock.json`. To update: `:lua vim.pack.update()`.

## Layout

```
init.lua
lua/core/       options, keymaps, autocmds, statusline
lua/plugins/    init.lua (vim.pack.add) + one file per area
lua/lsp/        init.lua (diagnostics, keymaps), servers.lua (overrides), mason.lua
lua/vscode_init.lua   used when running inside VS Code (vscode-neovim)
snippets/       extra snippets (JSON)
```

## Keymaps

Leader is `<Space>`. Press `<leader>` and wait to see hints (mini.clue).

**Editing / windows**

| Key | Action |
| --- | --- |
| `<leader>w` | write |
| `<leader>y` / `p` / `d` | system clipboard yank / paste / delete |
| `<leader>\|` / `<leader>-` | vertical / horizontal split |
| `<leader>h/j/k/l` | move between windows |
| `<S-Arrows>` | resize |
| `<leader>qw` / `<leader>qb` | close window / buffer |
| `<leader>ot` | open / hide the terminal (`2<leader>ot` for a second one; from inside, `<Esc><Esc>` first, then `<leader>ot` or `q`) |
| `gsa` `gsd` `gsr` | add / delete / replace surrounding |
| `J` / `K` (visual) | move lines |

**Find (pickers)**

| Key | Action |
| --- | --- |
| `<leader>tf` | smart find (recent + files) |
| `<leader>th` | files |
| `<leader>ts` / `<leader>tw` | grep / grep word |
| `<leader>tr` / `<leader>tb` | recent / buffers |
| `<leader>td` / `<leader>tD` | diagnostics (workspace / buffer) |
| `<leader>tl` / `<leader>tL` | symbols (document / workspace) |
| `<leader>tg` | git status |
| `<leader>tt` | TODO / FIXME |
| `<leader>tk` / `<leader>tH` | keymaps / help |
| `<leader>tc` | config files |
| `<leader>t.` | resume last picker |

**Files (Snacks explorer)**: `<leader>e` or `<leader>pv` opens the file tree on the right and reveals the current file (`nvim .` opens it too). It is minimal: `▸`/`▾` before folders and no guide lines.

| Key | Action |
| --- | --- |
| `l` / `<CR>` / `o` | open file or folder |
| `h` / `<BS>` | close folder / go up to the parent |
| `a` | create (end with `/` for a directory) |
| `r` / `d` | rename / delete |
| `c` / `m` | copy / move |
| `y` / `p` | yank / paste files |
| `H` / `I` | toggle hidden / ignored |
| `/` | filter |
| `q` | close |

To jump straight to a file, the pickers (`<leader>t…`) are faster.

**Notes** (`~/Documents/learning/notes`)

| Key | Action |
| --- | --- |
| `<leader>nn` | new note: asks for a title and opens `<title-slug>.md` in a floating window (an existing note opens at the end) |
| `<leader>nf` / `<leader>ns` | find / grep notes |
| `<leader>nh` | notification history |

In the note window, `q` saves and closes. Leaving the window also saves.

**LSP**

| Key | Action |
| --- | --- |
| `K` | hover |
| `D` | line diagnostics |
| `gd` / `gr` / `gi` / `gy` | definition / references / implementations / type |
| `<leader>ca` / `<leader>rn` | code action / rename |
| `<leader>cf` | format |
| `<leader>ui` / `<leader>uf` / `<leader>ud` | toggle inlay hints / format on save / diagnostics |

**Git**

| Key | Action |
| --- | --- |
| `]h` / `[h` | next / prev hunk |
| `<leader>gb` / `<leader>gB` | blame line / blame buffer |
| `<leader>gt` | toggle inline blame |
| `<leader>gs` / `<leader>gr` / `<leader>gp` | stage / reset / preview hunk |
| `<leader>gd` | diff against index |
| `<leader>gl` / `<leader>gL` | file history / repo log |
| `<leader>gg` | lazygit |
| `<leader>go` | open in browser |

## SQL (dadbod)

1. Add a `.nvim.lua` at the project root. Neovim asks once whether to trust it (`exrc`):

   ```lua
   vim.g.dbs = {
     { name = "dev", url = "sqlite:" .. vim.fn.getcwd() .. "/dev.db" },
     -- { name = "pg", url = "postgres://user:pass@localhost:5432/app" },
   }
   ```

   Keep `.nvim.lua` out of git if it contains credentials (it is in this repo's `.gitignore`).
2. `<leader>D` toggles the DB UI. Open a connection, then a table (it lists helpers such as *List*, *Columns* and *Indexes*), or create a new query buffer.
3. Every `.sql` file is connected to the first entry of `vim.g.dbs`, so completion suggests the real tables and columns, and `<leader>S` runs the whole file or the selection there.
4. SQL is not formatted on save.

**Postgres in docker compose.** Install the client once with `brew install libpq` (no server needed; this config adds its `bin` to the PATH if `psql` is missing). Then:

```yaml
# docker-compose.yml
services:
  db:
    image: postgres:17
    environment: { POSTGRES_USER: app, POSTGRES_PASSWORD: app, POSTGRES_DB: app }
    ports: ["5432:5432"]
```

```lua
-- .nvim.lua (completion + running queries)
vim.g.dbs = { { name = "app", url = "postgres://app:app@localhost:5432/app" } }
```

```jsonc
// postgres-language-server.jsonc (diagnostics)
{
  "db": { "host": "localhost", "port": 5432, "username": "app", "password": "app", "database": "app" }
}
```

With that file, [postgres-language-server](https://pg-language-server.com) (installed by Mason) starts in the project. It reports syntax errors as you type and, using the connection, unknown tables or columns and type errors. It also lints migrations. It only starts where that file exists. Keep both files out of git if they hold real credentials.

Run `docker compose up -d`, open Neovim, and any `.sql` file (migrations, sqlc queries) completes against that database. SQL inside Go strings gets no completion, so keep queries in `.sql` files (sqlc or `//go:embed`).

Without the UI: `:DB sqlite:dev.db select * from users`.

## TOML

[tombi](https://tombi-toml.github.io/tombi/) (installed by Mason) completes, validates and documents TOML from SchemaStore schemas, so `mise.toml`, `Cargo.toml`, `pyproject.toml` and similar work with no setup. It also formats on save (spacing only, keys are not reordered).

For a file SchemaStore doesn't know, put a schema at the top of it:

```toml
#:schema https://example.com/my-schema.json
```

`#:schema ./schema.json` (relative to the file) also works.

## Go

gopls handles completion, imports and formatting (goimports). Completion also suggests packages you haven't imported yet if they are already in the module cache (`~/go/pkg/mod`).

**Snippets** (`snippets/go.json`, on top of friendly-snippets' Go set: `ir`, `fp`, `tys`, `forr`, `tdt`…):

| Prefix | Creates |
| --- | --- |
| `iferr` | `if err != nil { return err }` |
| `errw` | `if err != nil { return fmt.Errorf("…: %w", err) }` |
| `errv` | `v, err := call()` plus the check |
| `hfn` | `func name(w http.ResponseWriter, r *http.Request)` |
| `route` | `mux.HandleFunc("GET /path", handler)` (Go 1.22+ routing) |
| `trun` | `t.Run("name", func(t *testing.T) { … })` |
| `ctxf` | `func Name(ctx context.Context) error` |

**Postfix completions** (built into gopls, shown with a `!`): type an expression, then `.` and pick one. `err.iferr!` writes `if err != nil { return 0, … }` with the right zero values for the function's returns. `err.ifnotnil!` gives an empty `if err != nil` block. Others: `x.print!`, `items.range!`, `s.append!`, `x.var!`, `m.keys!`, `s.len!`.

## ArkType

[arktype.nvim](https://arktype.io/docs/editor#neovim) highlights the syntax inside ArkType strings (`type({ name: "string > 2" })`) and keeps `os` out of vtsls auto-imports so `type` comes from arktype. Completion inside those strings comes from vtsls through blink, as for any TS project.

It is installed with the other plugins but **only loaded when a JS/TS file belongs to a project whose `package.json` depends on `arktype`**. Its inline error summaries ("lens") stay off, so diagnostics look the same as everywhere else. Once loaded, the `os` exclusion also applies to TS projects opened later in that session.

The first load compiles the ArkType tree-sitter parser (`cc` or the `tree-sitter` CLI). After updating plugins, run `:ArkTypeBuild` and restart. `:checkhealth arktype` shows the setup.

## C# / .NET

[easy-dotnet.nvim](https://github.com/GustavEikaas/easy-dotnet.nvim) gives Roslyn (completion, diagnostics, formatting, code actions), run/build/watch, a test runner, NuGet, EF Core and user secrets. It is installed with the other plugins but **only loaded when you open a C#/.NET file** (`.cs`, `.csproj`, `.sln`, `.slnx`, `.razor`, `.cshtml`, `Directory.*.props`) or run `:Dotnet`. Go, TS and the rest never load it. Works with .NET 11 / C# 15.

Install the tools once:

```bash
dotnet tool install -g EasyDotnet
dotnet tool install -g roslyn-language-server --prerelease
```

macOS adds `~/.dotnet/tools` to the PATH with a literal `~` that nothing expands, so this config adds the real path when it loads easy-dotnet (the fish config does the same for the shell).

**New files.** An empty `.cs` file that exists on disk (created with `a` in the explorer, or `:Dotnet new`) gets a file-scoped namespace and a class named after the file (`IFoo.cs` → interface). `:e Foo.cs` on a file that doesn't exist yet stays empty.

| Key | Action |
| --- | --- |
| `<leader>xr` / `<leader>xw` | run / watch (picks project and remembers it) |
| `<leader>xb` | build, errors in the quickfix list |
| `<leader>xt` / `<leader>xT` | test runner / test the whole solution |
| `<leader>xe` | errors across the solution |
| `<leader>xn` | new project or item (`dotnet new`) |
| `<leader>xa` / `<leader>xo` | add NuGet package / show outdated (`<leader>xu` / `<leader>xU` upgrade) |
| `<leader>xs` | user secrets |
| `<leader>Tr` / `<leader>Tf` | run test under cursor / tests in file |
| `<leader>Tp` | peek stack trace of a failed test |

In the test runner: `<leader>r` / `<leader>R` run one / all, `o` expand, `]f` next failure, `<leader>p` stack trace, `q` close. Everything else (EF migrations, clean, restore, pack…) is under `:Dotnet` (no arguments opens a picker). Diagnostics in an open file refresh on its next change. No debugger yet (needs nvim-dap). `:checkhealth easy-dotnet` shows the setup.

## Troubleshooting

- **Completion stops working.** blink.cmp is pinned to the stable `1.*` releases, which use a prebuilt fuzzy binary. Check `:checkhealth blink.cmp`, then look at `~/.local/state/nvim/blink.cmp.log`.
- **A language server does not start.** Check `:checkhealth vim.lsp` and `:Mason`. Servers are enabled only if their binary exists, so restart after Mason installs something new.
- **Parsers fail to compile.** Run `:checkhealth nvim-treesitter` and check that the `tree-sitter` CLI is installed.

## License

[MIT](LICENSE)
