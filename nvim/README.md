# Neovim

This directory contains the repository-managed LazyVim configuration and is linked to `~/.config/nvim`. It uses the official LazyVim starter structure with local changes under `lua/config/` and `lua/plugins/`.

This configuration requires Neovim 0.12.0 or newer: the locked nvim-treesitter revision uses 0.12 APIs. LazyVim's own minimum version is not sufficient for this lockfile. Track `lazy-lock.json` so plugin revisions remain reproducible; review and commit lockfile changes after `:Lazy sync`.

## Language support

- C/C++: `clangd` with background indexing and clang-tidy diagnostics.
- Python: Pyright and Ruff.
- Rust: rust-analyzer with Clippy checks through rustaceanvim.
- Go: gopls with gofumpt formatting and staticcheck analysis.
- Lua: `lua_ls` and Stylua from LazyVim's core configuration.

Language extras are declared in `lazyvim.json`; LazyVim/Mason installs the configured LSP servers and selected formatters, including `clang-format`. On Linux arm64, Mason does not provide a compatible clangd binary. Install the distro `clangd` package; the configuration disables Mason management for that server and uses `/usr/bin/clangd` when present, retaining LazyVim's flags. Other platforms keep the upstream Mason behavior.

Rust's `rust-analyzer`, `rustfmt`, and `clippy` come from the Rust toolchain.

## Formatting

Conform is configured for:

- Lua: `stylua`
- Python: `isort`, then `black`
- Go: `goimports`, then `gofumpt`
- Rust: `rustfmt`
- C/C++: `clang-format` on demand

C/C++ format-on-save remains disabled. Use `<leader>cf` to format a C/C++ buffer manually.

## Markdown rendering

Markdown files render inside the terminal with `render-markdown.nvim`. Use
`<leader>um` (Space, then `u`, then `m`) or `:RenderMarkdown toggle` to toggle
rendering. Insert mode and the cursor line show the source for editing.
Treesitter's `markdown` and `markdown_inline` parsers come from LazyVim's core
configuration. No browser is required.

## Source reading with OpenCode

`sudo-tee/opencode.nvim` connects a right-side chat panel to the OpenCode CLI.
Install the CLI with `brew install anomalyco/tap/opencode-v2` (also declared in
the root Brewfile), then run `opencode` and `/connect` to connect your provider.
For an existing ChatGPT Plus/Pro subscription, select OpenAI and its subscription
sign-in option; API-key billing is separate. Authentication stays outside this
repository. Use `<leader>op` to select the intended provider and model before
sending code; do not assume the automatically selected model uses your subscription.

Run `:Lazy install` after pulling this configuration, restart Neovim, and use
`:checkhealth opencode` to check the CLI and server connection.

New sessions default to `plan`. This is a reading/planning default, not a
read-only sandbox: OpenCode permissions still determine what the agent may do.
Prompts include the current file and enabled editor context; cursor context
includes the current line and five lines on either side. Check the context bar
before sending sensitive code. Type `#` in the input to inspect or remove context.

| Key | Action |
| --- | --- |
| `<leader>oi` | Open the prompt in Insert mode |
| `<leader>oy` in Visual mode | Attach the selection, including its source location |
| `<leader>ot` | Switch between chat and code |
| `<leader>og` | Hide or restore the panel |
| `<leader>op` | Select provider and model |
| `gf` in chat output | Open the file referenced at the cursor |
| `gr` in the panel | Browse code references |
| `<Esc>`, then `<CR>` in the input | Leave Insert mode and send the prompt |

Chat output shares the existing Markdown renderer. Keep normal LSP navigation
for definitions and references. Ask the agent for file paths, symbols, line
numbers, and a small reading sequence; attach the next confusing selection in
the same session. Editor position provides location, not proof of what you have
understood, so state which part is clear and which question remains.

## Code locations from Codex

Use Neovim's built-in commands; no custom location parser is configured:

- From the shell: `nvim +1626 path/to/file.py`.
- Inside Neovim: `:edit +1626 path/to/file.py`.
- When `path/to/file.py:1626` appears in a buffer (including a terminal buffer),
  place the cursor on the filename and press `gF` in Normal mode. `gf` opens the
  file without using the line number. In a terminal buffer, first leave Terminal
  mode with `<C-\\><C-n>`.

For pasted references, use a scratch buffer (`:new`, then `:setlocal buftype=nofile
bufhidden=wipe noswapfile`), paste the reference, press Escape, and use `gF` on
the filename. Remove Markdown escape characters such as `\_` first. `:edit`
does not interpret a `:line` suffix; use its `+line` argument instead. Relative
paths depend on the current directory (`:pwd`); absolute paths avoid ambiguity.
See `:help gF` and `:help +cmd` for the built-in behavior.

## Treesitter installation

Mason manages `tree-sitter-cli` (0.26.1 or newer for the locked parser installer) and loads before Treesitter so an outdated system
CLI cannot take precedence. A C compiler, `curl`, and `tar` are also required.
The first launch installs missing parsers; allow installation to finish.
For parser errors, run `:checkhealth nvim-treesitter` and inspect `:TSLog`.
After updating the plugin, use `:TSUpdate` to rebuild compatible parsers.

## File navigation

Neo-tree is intentionally not enabled. Use `<leader>e` (Space, then `e` by default) to run Yazi at the LazyVim project root in a Snacks floating terminal; the terminal closes when Yazi exits and returns to Neovim. From Zsh, `y` uses the shell wrapper. Yazi configuration lives under `../yazi/`.
