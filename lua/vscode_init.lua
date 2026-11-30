-- Config used when Neovim runs inside VSCode (vscode-neovim extension).
-- Reuses the plain-vim parts of this config and maps the rest to VSCode commands.

local vscode = require("vscode")

-- leader is set in init.lua

vim.opt.ignorecase = true
vim.opt.smartcase = true

-- shared, editor-agnostic config (clipboard maps, <leader>w, visual indent, yank highlight)
require("core.keymaps")
require("core.autocmds")

-- surround, same mappings as in plugins/minirc.lua
pcall(vim.cmd.packadd, "mini.nvim")
local ok, surround = pcall(require, "mini.surround")
if ok then
	surround.setup({
		mappings = {
			add = "gsa",
			delete = "gsd",
			find = "gsf",
			find_left = "gsF",
			highlight = "gsh",
			replace = "gsr",

			suffix_last = "l",
			suffix_next = "n",
		},
	})
end

local function action(cmd)
	return function()
		vscode.action(cmd)
	end
end

local function map(mode, lhs, cmd)
	vim.keymap.set(mode, lhs, action(cmd), { silent = true })
end

-- runs JS in the extension host (the `vscode` API and `args` are in scope)
local function js(code, args)
	return function()
		vscode.eval_async(code, { args = args })
	end
end

-- window / pane navigation (also reaches the explorer on the right and the panel below)
map("n", "<leader>h", "workbench.action.navigateLeft")
map("n", "<leader>j", "workbench.action.navigateDown")
map("n", "<leader>k", "workbench.action.navigateUp")
map("n", "<leader>l", "workbench.action.navigateRight")

-- splits
map("n", "<leader>|", "workbench.action.splitEditor")
map("n", "<leader>-", "workbench.action.splitEditorDown")

-- like <C-w>q: close the WINDOW without closing its files. Its tabs move into the
-- neighbor group (nothing is closed), then the neighbor goes back to the file it was
-- showing, so it looks like the window you were in just closed. Same idea as Zed's
-- pane::JoinIntoNext + ctrl-^.
local close_window = [[
const groups = vscode.window.tabGroups;
if (groups.all.length < 2) return;
const key = (t) => (!t ? undefined : t.input && t.input.uri ? t.input.uri.toString() : t.label);
const closing = groups.activeTabGroup.viewColumn;
// what every other window shows now (columns after the closing one shift down by one)
const shown = groups.all
  .filter((g) => g.viewColumn !== closing)
  .map((g) => ({ column: g.viewColumn > closing ? g.viewColumn - 1 : g.viewColumn, key: key(g.activeTab) }));
await vscode.commands.executeCommand("workbench.action.joinTwoGroups");
await new Promise((resolve) => setTimeout(resolve, 20));
const now = groups.activeTabGroup;
const before = shown.find((s) => s.column === now.viewColumn);
if (!before || before.key === undefined) return;
const index = now.tabs.findIndex((t) => key(t) === before.key);
if (index >= 0 && !now.tabs[index].isActive) {
  await vscode.commands.executeCommand("workbench.action.openEditorAtIndex", index);
}
]]
vim.keymap.set("n", "<leader>qw", js(close_window), { silent = true })
map("n", "<leader>qj", "workbench.action.joinTwoGroups")
-- close the BUFFER (current file)
map("n", "<leader>qb", "workbench.action.closeActiveEditor")
-- only this file, in a single window
vim.keymap.set(
	"n",
	"<leader>qo",
	js([[
await vscode.commands.executeCommand("workbench.action.closeOtherEditors");
await vscode.commands.executeCommand("workbench.action.closeEditorsInOtherGroups");
]]),
	{ silent = true }
)
map("n", "<leader>qu", "workbench.action.reopenClosedEditor")
map("n", "<leader>qz", "workbench.action.toggleMaximizeEditorGroup")

-- resize
map("n", "<S-Up>", "workbench.action.increaseViewHeight")
map("n", "<S-Down>", "workbench.action.decreaseViewHeight")
map("n", "<S-Left>", "workbench.action.increaseViewWidth")
map("n", "<S-Right>", "workbench.action.decreaseViewWidth")

-- pickers
map("n", "<leader>th", "workbench.action.quickOpen")
map("n", "<leader>tf", "workbench.action.quickOpen")
map("n", "<leader>ts", "workbench.action.quickTextSearch")
map("n", "<leader>t.", "workbench.action.quickTextSearch")
map("n", "<leader>tr", "workbench.action.openRecent")
-- buffers: every open file, from every window; picking one opens it in the current window
-- (VSCode's own "show all editors" focuses the window that owns the file instead)
local buffers = [[
const seen = new Set();
const items = [];
for (const group of vscode.window.tabGroups.all) {
  for (const tab of group.tabs) {
    const uri = tab.input && tab.input.uri;
    if (!uri || seen.has(uri.toString())) continue;
    seen.add(uri.toString());
    items.push({
      label: tab.label + (tab.isDirty ? " ●" : ""),
      description: vscode.workspace.asRelativePath(uri),
      iconPath: vscode.ThemeIcon.File,
      resourceUri: uri,
      uri,
    });
  }
}
const pick = await vscode.window.showQuickPick(items, { placeHolder: "Buffers", matchOnDescription: true });
if (pick) await vscode.commands.executeCommand("vscode.open", pick.uri);
]]
-- global so keybindings.json can call it where neovim gets no keys (explorer, empty window)
function _G.VscodeBuffers()
	vscode.eval_async(buffers)
end
vim.keymap.set("n", "<leader>tb", _G.VscodeBuffers, { silent = true })
map("n", "<leader>td", "workbench.actions.view.problems")
map("n", "<leader>tD", "workbench.actions.view.problems")
map("n", "<leader>tl", "workbench.action.gotoSymbol")
map("n", "<leader>tL", "workbench.action.showAllSymbols")
map("n", "<leader>tg", "workbench.view.scm")
map("n", "<leader>tk", "workbench.action.openGlobalKeybindings")
map("n", "<leader>tc", "workbench.action.openSettingsJson")
map("n", "<leader>tp", "workbench.action.showCommands")
-- grep the word under the cursor / the selection
vim.keymap.set("n", "<leader>tw", function()
	vscode.action("workbench.action.findInFiles", { args = { { query = vim.fn.expand("<cword>") } } })
end, { silent = true })
vim.keymap.set("x", "<leader>tw", function()
	local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
	vscode.action("workbench.action.findInFiles", { args = { { query = table.concat(lines, "\n") } } })
end, { silent = true })

-- explorer (opens, focuses and reveals the current file; <leader>e / q closes it from inside)
map("n", "<leader>e", "workbench.files.action.showActiveFileInExplorer")
map("n", "<leader>pv", "workbench.files.action.showActiveFileInExplorer")

-- lsp
map("n", "K", "editor.action.showHover")
map("n", "D", "editor.action.showHover")
map("n", "gd", "editor.action.revealDefinition")
map("n", "gr", "editor.action.goToReferences")
map("n", "gi", "editor.action.goToImplementation")
map("n", "gy", "editor.action.goToTypeDefinition")
map("n", "gD", "editor.action.revealDeclaration")
map({ "n", "x" }, "<leader>ca", "editor.action.quickFix")
map("n", "<leader>rn", "editor.action.rename")
map("n", "<leader>cf", "editor.action.formatDocument")
map("x", "<leader>cf", "editor.action.formatSelection")
map("n", "]d", "editor.action.marker.next")
map("n", "[d", "editor.action.marker.prev")

-- git
map("n", "]h", "workbench.action.editor.nextChange")
map("n", "[h", "workbench.action.editor.previousChange")
map({ "n", "x" }, "<leader>gs", "git.stageSelectedRanges")
map({ "n", "x" }, "<leader>gr", "git.revertSelectedRanges")
map("n", "<leader>gS", "git.stage")
map("n", "<leader>gp", "editor.action.dirtydiff.next")
map("n", "<leader>gb", "git.blame.toggleEditorDecoration")
map("n", "<leader>gt", "git.blame.toggleEditorDecoration")
map("n", "<leader>gd", "git.openChange")
-- lazygit in a terminal tab inside the editor area; the tab closes when lazygit quits
local lazygit = vim.fn.exepath("lazygit")
vim.keymap.set(
	"n",
	"<leader>gg",
	js(
		[[
vscode.window.createTerminal({
  name: "lazygit",
  shellPath: args.bin,
  location: vscode.TerminalLocation.Editor,
}).show();
]],
		{ bin = lazygit ~= "" and lazygit or "lazygit" }
	),
	{ silent = true }
)

-- toggles
map("n", "<leader>uw", "editor.action.toggleWordWrap")
