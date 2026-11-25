# Neovim config

A small Neovim setup built on the native plugin manager (`vim.pack`). It targets TypeScript/Node, Go, Svelte/Solid, C# and SQL (SQLite first).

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
| .NET SDK | C# (roslyn) |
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
snippets/       extra VS Code-style snippets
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

**Files (Snacks explorer)**: `<leader>e` or `<leader>pv` opens the file tree on the right and reveals the current file (`nvim .` opens it too). It is styled like VS Code: `▸`/`▾` before folders and no guide lines.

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
3. In a `.sql` buffer, `<leader>S` runs the whole file or the selection. Completion suggests tables and columns from the live connection.
4. On save, SQL is formatted with `sql-formatter` using the SQLite dialect. Add `.sql-formatter.json` to the project to change that.

Without the UI: `:DB sqlite:dev.db select * from users`.

## C#

[roslyn.nvim](https://github.com/seblyng/roslyn.nvim) finds the `.sln`/`.slnx`/`.csproj` and starts Roslyn (installed by Mason). Use `:Roslyn target` to switch solutions. Formatting uses `csharpier`.

**New files.** When you create an empty `.cs` file inside a project (`:e Foo.cs` or `a` in the explorer), it gets a file-scoped namespace and a class named after the file:

```cs
namespace MyApp.Features.Todos;

public class CreateTodo
{
}
```

The namespace is built from `<RootNamespace>` (taken from the `.csproj`, then `Directory.Build.props`, then the project name), followed by the folders down to the file. Files outside a project and `Program.cs` are left alone.

**Snippets** (`snippets/csharp.json`; type names default to the file name):

| Prefix | Creates |
| --- | --- |
| `class` / `sclass` / `struct` | class / static class / struct |
| `enum` / `interface` | enum / interface |
| `record` / `rstruct` | positional record / readonly record struct |
| `vslice` / `vs` / `vertical` | vertical slice: static class with `Request`, `Response`, `MapEndpoint` and `Handler` |
| `ctor` | constructor |
| `prop` / `propg` | auto property / get-only property |
| `method` / `amethod` | method / async method |
| `foreach` / `try` / `cw` | loop / try-catch / `Console.WriteLine` |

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

## Troubleshooting

- **Completion stops working.** blink.cmp is pinned to the stable `1.*` releases, which use a prebuilt fuzzy binary. Check `:checkhealth blink.cmp`, then look at `~/.local/state/nvim/blink.cmp.log`.
- **A language server does not start.** Check `:checkhealth vim.lsp` and `:Mason`. Servers are enabled only if their binary exists, so restart after Mason installs something new.
- **Parsers fail to compile.** Run `:checkhealth nvim-treesitter` and check that the `tree-sitter` CLI is installed.

## License

[MIT](LICENSE)
