# Minimalish-Nvim

A Neovim config built on `vim.pack`. No plugin manager, no bootstrap script.

Needs Neovim 0.12 (stable).

## Dependencies

```sh
paru -S --needed git ripgrep fd tree-sitter-cli zoxide wl-clipboard lazygit \
  lua-language-server bash-language-server pyright ruff \
  typescript-language-server stylua shfmt prettier
```

A Nerd Font is needed for icons. `zoxide`, `wl-clipboard` and `lazygit` are
optional. `imagemagick` lets snacks.nvim show non-PNG images; inside tmux it
also needs `set -g allow-passthrough on`.

Language servers for the rest of the enabled languages. Skip any you don't
use; a missing server just never attaches.

```sh
paru -S --needed gopls clang rust-analyzer jdk-openjdk jdtls csharp-ls \
  vscode-json-languageserver vscode-html-languageserver \
  vscode-css-languageserver yaml-language-server marksman taplo-cli \
  php npm vue-language-server tailwindcss-language-server
sudo npm i -g intelephense @angular/language-server
```

## Language servers

Native `vim.lsp`, no nvim-lspconfig or Mason. Each server has a config in
`lsp/<name>.lua` and is turned on in `lua/lsp.lua`. Servers come from the
system package manager or npm.

| Language              | Server                                    |
| --------------------- | ----------------------------------------- |
| Lua                   | lua_ls                                    |
| Bash                  | bashls                                    |
| Python                | pyright + ruff                            |
| JS / TS               | ts_ls                                     |
| Vue                   | vue_ls + ts_ls (`@vue/typescript-plugin`) |
| Angular               | angularls                                 |
| Tailwind              | tailwindcss                               |
| PHP                   | intelephense                              |
| Go                    | gopls                                     |
| C / C++               | clangd                                    |
| Rust                  | rust_analyzer                             |
| Java                  | jdtls                                     |
| C#                    | csharp_ls                                 |
| JSON / YAML / TOML    | jsonls, yamlls, taplo                     |
| HTML / CSS / Markdown | html, cssls, marksman                     |

clangd needs a `compile_commands.json` (CMake:
`-DCMAKE_EXPORT_COMPILE_COMMANDS=ON`) or `compile_flags.txt` in the project.
jdtls keeps a per-project index under `~/.cache/nvim/jdtls/`, and
`lsp/jdtls.lua` opens `jdt://` class files so `gd` works into the JDK.

jsonls has schemas for `package.json` and `tsconfig*.json`. angularls only
starts in projects with `angular.json` or `nx.json`; tailwindcss only starts
inside a project. The Vue plugin path in `lsp/ts_ls.lua` matches Arch's
`vue-language-server` package.

To add a language: install the server, add `lsp/<name>.lua` with `cmd`,
`filetypes` and `root_markers`, then add `<name>` to `vim.lsp.enable` in
`lua/lsp.lua`. Check it with `:checkhealth vim.lsp`.

## Install

Back up an existing config first:

```sh
mv ~/.config/nvim ~/.config/nvim.bak
mv ~/.local/share/nvim ~/.local/share/nvim.bak
mv ~/.local/state/nvim ~/.local/state/nvim.bak
```

Then:

```sh
git clone https://github.com/JuicyGoose007-coder/minimalish-nvim ~/.config/nvim
nvim
```

First launch clones the plugins and builds treesitter parsers. Restart after.

## Plugins

| Plugin                      |                                                       |
| --------------------------- | ----------------------------------------------------- |
| rose-pine                   | colorscheme                                           |
| nvim-treesitter             | syntax highlighting and code parsing                  |
| mini.icons                  | file and language icons                               |
| mini.pairs                  | auto-close brackets and quotes                        |
| Harpoon 2                   | pin files and jump directly between them              |
| mini.hipatterns             | hex colors shown in their color                       |
| nvim-ts-autotag             | auto-close and auto-rename HTML / JSX / Vue tags      |
| gitsigns.nvim               | git hunk signs, stage, blame, diff                    |
| zdiff.nvim                  | every changed file in one diff buffer                 |
| diffview.nvim               | side-by-side Git diffs and file history               |
| remark.nvim                 | review comments on code, copied out for AI or GitHub  |
| conform.nvim                | format-on-save (stylua, shfmt, prettier, etc.)        |
| blink.cmp                   | completion engine, also for the `:` command line      |
| which-key.nvim              | keymap popup on leader press                          |
| lazydev.nvim                | lua_ls support for neovim plugin APIs                 |
| snacks.nvim                 | picker, explorer, terminal, dashboard, notifier, more |
| sidekick.nvim               | AI CLI in a split, send file / selection to it        |
| vim-tmux-navigator          | `<C-h/j/k/l>` pane switching with tmux                |
| tiny-cmdline.nvim           | centered floating command line                        |
| tiny-inline-diagnostic.nvim | diagnostics as inline messages                        |
| tabout.nvim                 | `<Tab>` jumps out of brackets and quotes              |
| nvim-hlslens                | match count overlay on search                         |
| bufferline.nvim             | buffer tabs                                           |
| lualine.nvim                | statusline                                            |

Built in instead of a plugin: undo tree (`nvim.undotree`), diagnostics lists
(quickfix and location list), and treesitter selection (`an` / `in`).

## Keymaps

Leader is `<Space>`.

| Key                                        |                                                                     |
| ------------------------------------------ | ------------------------------------------------------------------- |
| `<leader>?`                                | list buffer-local keymaps                                           |
| `<leader>f`                                | find files                                                          |
| `<leader>g`                                | live grep                                                           |
| `<leader>*`                                | grep word under cursor                                              |
| `<leader>/`                                | search this file                                                    |
| `<leader>z`                                | jump to project                                                     |
| `<leader>sb` `sr` `sh` `sk` `ss` `sd` `sl` | buffers, recent, help, keymaps, symbols, diagnostics, open buffers  |
| `<leader>sF` `sG`                          | files / grep from home                                              |
| `<leader>p`                                | registers                                                           |
| `<leader>e`                                | file explorer                                                       |
| `<C-Space>j`                               | toggle terminal                                                     |
| `gx`                                       | open URL, or file under cursor                                      |
| `<leader>o`                                | open current file in Chrome                                         |
| `<leader>va`                               | pin current file                                                    |
| `<leader>vv`                               | toggle Harpoon menu                                                 |
| `<leader>v1`–`<leader>v4`                  | jump to pinned slot                                                 |
| `<leader>vp` / `<leader>vn`                | previous / next pinned file                                         |
| `]c` `[c`                                  | next / prev hunk                                                    |
| `<leader>hs` `hr` `hp` `hb` `hd`           | stage, reset, preview, blame, diff hunk                             |
| `<leader>G`                                | lazygit                                                             |
| `<leader>hz` `hm`                          | diff all changes / branch vs main (zdiff)                           |
| `<leader>hv` `hV`                          | side-by-side diff: working tree / branch vs main (diffview, `q` closes) |
| `<leader>hf` `hF`                          | file history: current file / whole repo                             |
| `<leader>do` `dc` `df`                     | no-git side-by-side diff: unsaved vs disk / clipboard / another file |
| `<leader>dw` `dq` `dd`                     | toggle diff on window, close diff, `:DiffTool` two dirs             |
| `<leader>rc` `rf`                          | review comment on line or selection / file                          |
| `<leader>re` `rx` `rl` `rv` `rd`           | review: edit, delete, list, view, copy all                          |
| `gd`                                       | go to definition                                                    |
| `grn` `gra` `grr` `gri` `gO`               | rename, code action, references, implementation, symbols (built in) |
| `]]` `[[`                                  | next / prev reference                                               |
| `<leader>xx` `xX` `xq` `xl`                | diagnostics to quickfix / loclist, open quickfix / loclist          |
| `<leader>cf`                               | format                                                              |
| `<leader>aa` `as` `at` `af` `av` `ap`      | AI CLI: toggle, select, send this / file / selection, prompt        |
| `van` then `an` / `in`                     | select code node, grow / shrink (built in)                          |
| `U` / `<leader>U`                          | redo / undo tree                                                    |
| `<A-j>` `<A-k>`                            | move line or selection                                              |
| `<S-h>` `<S-l>`                            | prev / next buffer                                                  |
| `<leader>bb` `bd` `bo`                     | last buffer, delete buffer, delete other buffers                    |
| `<leader>rw` `rs`                          | replace word under cursor, substitute in buffer / selection         |
| `<leader>\|b` `\|v`                        | horizontal / vertical split (type a file name)                      |
| `<leader>D`                                | delete to void                                                      |
| `p` (visual)                               | paste without yanking the selection                                 |
| `<Esc>`                                    | clear search highlight and multicursors                             |
| `<leader>w` `q`, `<C-s>` `<C-q>`           | write, quit                                                         |
| `<leader>u` `R`                            | update plugins, restart                                             |
| `<leader>n` `N`                            | notification history, dismiss                                       |

Completion is blink.cmp on the `default` preset: `<C-n>`/`<C-p>` move, `<C-y>`
accepts, `<C-e>` or `<CR>` takes the ghost text (`<CR>` falls back to a
newline when nothing is shown), `<C-g>` cancels. `<Tab>`/`<S-Tab>` are
left to tabout.nvim for jumping out of brackets and quotes. On the `:` command
line the menu opens as you type; `/` and `?` search stay plain.

`<C-h/j/k/l>` are used by vim-tmux-navigator for moving between Nvim splits
and tmux panes.

In the zdiff view, `<Tab>` expands or collapses a file, `<CR>` opens the
source line, `R` refreshes and `q` closes. remark won't comment inside the
diff, so `<CR>` to the file, comment, then `<C-o>` back.

In the file explorer, `l` / `h` open and close folders, `a` adds a file (end
with `/` for a folder), `r` renames, `d` deletes, `c` / `m` copy and move,
and `H` / `I` show hidden / ignored files.

Some builtins are tweaked: `n` `N` `<C-d>` `<C-u>` recenter, `J` keeps the
cursor in place, and a bare `j`/`k` moves by wrapped line. With
`cmdheight=0`, pending keys and macro recording show in the statusline.
