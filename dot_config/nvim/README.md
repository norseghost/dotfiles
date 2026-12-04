# Neovim config (vim.pack, Neovim 0.12+)

Zip layout: `nvim/` -> `~/.config/nvim`, `vale/` -> `~/.config/vale`.
Tested headless on Neovim 0.12.6 (clean install, lockfile restore, real clangd, real Vale/vale-ls,
real ansibug debug session; QMK commands against a stand-in `qmk`).

## Layout

```
init.lua              leaders, then lua/{options,keymaps,autocmds}
lua/blog.lua          :Blog serve|build|prod|new   (Hugo / Jekyll)
lua/bib.lua           citation picker (<leader>mc)
lua/qmk.lua           :Qmk compile|flash|compiledb
lua/term.lua          terminal-split runner shared by blog + qmk
plugin/               auto-sourced, one context per file (vim.pack.add + setup + keymaps)
  ui.lua              colorscheme, statusline, key hints, indent guide, zoom/zen
  workspace.lua       picker, buffers, sessions, scratch files
  editing.lua         pairs, surround, move, align, whitespace trim, dial, sudo-write
  coding.lua          treesitter, LSP (lspconfig + mason), neogen, TODOs, luapad
  qmk.lua  dap.lua  test.lua    keyboards / debugging (python, lua, ansible) / pytest
  git.lua             mini.diff + mini.git + neogit
  markdown.lua        render-markdown, mkdnflow, markdown.nvim
  writing.lua         blog + citations, spelling (spellwand), zk notes
  tex.lua             vimtex (delete this + ftplugin/tex.lua if unused)
after/lsp/            per-server OVERRIDES on top of nvim-lspconfig's defaults
ftdetect/ ftplugin/ snippets/ spell/
```

**Why `after/lsp/`, not `lsp/`:** `lsp/<name>.lua` files merge in runtimepath order, and the
config dir comes *before* plugins, so nvim-lspconfig's file wins any conflict (verified).
`after/lsp/` merges last. Use `lsp/` only for a server lspconfig doesn't know.
New language = add its name to the list in `plugin/coding.lua`; override only what differs.

## First run on a new machine

1. `nvim` — vim.pack restores every plugin at the lockfile revision (answer **Always** once).
2. `:MasonEnsure` — installs the servers/tools in `plugin/coding.lua` (not on Termux: `pkg`).
3. `vale sync` — downloads the Harper rules into `~/.config/vale/styles/`.
4. Elsewhere: `tree-sitter` CLI + C compiler (parsers), `rg`, `zk`, `hugo`/`jekyll`, `qmk`,
   and for the Ansible debugger `pip install ansibug` into the venv with ansible-core
   (**ansibug 0.3.2 crashes on ansible-core 2.21; use `ansible-core<2.21`**; point
   `vim.g.ansibug_python` at that python if it isn't `$VIRTUAL_ENV`/pipx).

`<leader>pu` update (review buffer, `:write` applies) · `<leader>pp` list · `<leader>pc`
delete unused · `<leader>ph` health. Neovim rewrites `nvim-pack-lock.json` in place, so with
chezmoi run `chezmoi re-add` after updates.

## Keys (hints appear after 300 ms: `<Space>`, `g`, `z`, `s`, `[`, `]`, `<C-w>` ...)

| prefix | | prefix | |
|---|---|---|---|
| `f F b /` | files, grep, buffers, in buffer | `g…` | git: `gh`/`gH` stage/reset hunk, `]h [h`, `<leader>g*` |
| `s…` | search pickers | `d…` | debug (python, lua, ansible) |
| `t…` | toggles, tabs, `tf` format-on-save | `T…` | tests (neotest) |
| `x…` | diagnostics, quickfix, TODOs | `B…` | blog |
| `z…` | `zm` zen, `zz` zoom, zk notes | `K…` | QMK: `Kc` compile, `Kf` flash, `Kd` compile db |
| `p…` | plugins | `m…` | markdown (`ml` link, `mc` citation) |

Wrapping existing text is surround's job: `saiw"` wraps the word, `sa"` on a selection,
`sd"` / `sr"'` delete / replace. `sa(` pads with spaces, `sa)` doesn't.
mkdnflow keys that clashed with the leader map moved to `\` with the same trailing key:
`\p` link from clipboard, `\dr` `\dc` delete table row/column (fold keys off; use `za`/`zM`).

## Native vs mini

Native: whitespace trim on save, zoom (own tab), zen (centred float), restore cursor,
completion, snippets, `gc`, undotree, sessions' `:mksession` underneath.
mini: icons, statusline, key hints, picker/extra, bufremove, pairs, surround, move, align,
indentscope, diff, git, sessions, hipatterns. Dropped without replacement: smooth scrolling,
the custom statuscolumn, the tabline (native tabline shows when you have 2+ tabs).

## Prose: Vale (Harper is gone)

`vale/.vale.ini` = `Vale` (repeated words; **Terms = capitalisation fixes** from
`styles/config/vocabularies/Martin/accept.txt`, e.g. json -> JSON) + the `Harper` package
(Harper's rules ported to Vale) + `Martin` (generated from the two blogs: semicolon overuse,
long sentences, hedges, heading case). Spelling stays native/spellwand (`Vale.Spelling = NO`);
`Harper.OkToOkay` is off because you write "OK". vale-ls lints as you type.

Danish: Vale's Hunspell handles Danish compounds (Vim's `:mkspell` does not: it ignores the
dictionary's COMPOUNDBEGIN/MIDDLE/END flags). Your issue #1065 is fixed in Vale 3.27. To use it,
put Stavekontrolden's `da_DK.aff/.dic` in `~/.config/vale/styles/config/dictionaries/`
(e.g. `npm pack dictionary-da`), then uncomment the `[_posts/da/*.md]` section in `.vale.ini`.

## Codebook / ltex / spellwand

codebook: code only (c, lua, python, ruby, toml). spellwand: the benzhou1 fork (multi-line
`@spell` fix); suggestions are in the diagnostic text and show when you leave insert mode
(upstream deliberately never lints mid-typing). `<c-s>` / `<C-x>s` fix or suggest while typing.

## Things to know

- `maplocalleader` was a typo (`maplocallleader`), so it was `\`; now explicit.
- `<leader>q` is `:quit` (was `:q!`); diagnostics float is `<leader>xd`; tests are `<leader>T*`.
- QMK keymaps never format on save (hand-aligned matrices); `gq` still works.
- C uses cindent, not treesitter indent (treesitter indent: lua, python, bash only).
- mkdnflow's bibliography module is on only when a `.bib` exists (it crashed otherwise).
- A QMK compile database is needed for clangd to see QMK's headers: `:Qmk compiledb`.

## Hugo archetype (`:Blog new` calls `hugo new content`)

```
---
title: "{{ replace .File.ContentBaseName "-" " " | title }}"
slug: {{ .File.ContentBaseName }}
date: {{ .Date }}
draft: true
categories: []
tags: []
---
```

- I use userspace QMK keymaps https://docs.qmk.fm/feature_userspace
  my fork is https://github.com/norseghost/qmk_firmware/tree/master/users/norseghost
  i have a rev4 keebio iris and a keyboardio atreus
  rework qmk tooling

- can kspell autocomplete be tuned somehow? it works, but triggers inconsistently and is slow

- gitsigns.nvim has an indicator for a changed line that is staged but not
  committed. Can mini.diff replicate this behavior.

- open the build terminal (qmk/blogs) in a small split, in a corner.
  Ideally open it hidden, with a toggle to bring it forward in a floating
  window. With a notification if there is something to check (ie non zero exit code)

- citation autocomplete: I want to type `@`, as the start of a word, and
  have neovim fill in pandoc or jekyll-scholar syntx as appropriate.
