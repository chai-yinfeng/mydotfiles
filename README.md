# dotfiles

Portable user-level configuration for my macOS development environment, with basic compatibility for Arch Linux and Ubuntu arm64.

This repository is the source of truth for reusable shell, editor, terminal, and development workflow configuration.
It is not intended to capture full machine provisioning, hardware drivers, host-specific networking, secrets, or other one-off local state.

---

## Repository scope

### Included in this repository
- `git`
- `zsh`
- `starship`
- `tmux`
- `neovim`
- `yazi`
- macOS package declarations in `Brewfile`
- Shared agent instructions (`codex/AGENTS.md`), Claude Code workflow (`claude/`), maintained skills (`skills/`), and agent link script (`scripts/sync-agents.sh`)

### Explicitly excluded from this repository
- GPU drivers
- display manager and desktop environment state
- host-specific power management settings
- SSH private keys
- local SSH client configuration on other machines
- machine-specific network addresses, aliases, and credentials
- secrets, tokens, API keys, and private infrastructure details
- caches, histories, generated plugin/runtime data, and package manager state

---

## System baseline

This configuration is used primarily on macOS arm64. Arch Linux and Ubuntu arm64 remain secondary compatibility environments; package names and tool locations differ, and this repository does not provision full machines.

Compatibility depends on the distribution release, architecture, package versions, and executable names. Validate each target environment; macOS verification alone does not establish Linux compatibility.

The primary macOS baseline assumes:

- macOS on Apple Silicon
- Homebrew installed
- a normal user account
- GitHub access configured

The secondary Linux environments assume:

- Arch Linux desktop or Ubuntu arm64 under VMware
- the relevant system package manager and a normal user account
- GitHub access configured

Host-specific drivers, desktop state, and networking remain outside the portable user-space layer.

---

## Design principles

- prefer explicit configuration over framework magic
- keep machine-specific settings out of portable dotfiles
- keep shell behavior understandable and maintainable
- avoid storing secrets or private infrastructure details
- treat this repository as both configuration storage and environment documentation
- document required tools even when they are not tracked as files in the repo

---

## Managed configuration layout

Current or intended tracked files:

- `git/.gitconfig`
- `zsh/.zshrc`
- `starship/starship.toml`
- `tmux/.tmux.conf`
- `nvim/`
- `yazi/`
- `bat/`
- `Brewfile` (macOS package manifest, not a configuration symlink)
- `codex/AGENTS.md`
- `claude/CLAUDE.md` and `claude/agents/implementer.md`
- `skills/playwright/`
- `scripts/sync-agents.sh`

The exact directory layout may evolve, but the boundary remains the same:
portable user configuration belongs here, machine-local operational state does not.

The managed `~/.zshrc` links to `zsh/.zshrc` and optionally sources `~/.zshrc.local`. Link `nvim/` to `~/.config/nvim`, `yazi/` to `~/.config/yazi`, and `bat/` to `~/.config/bat`; keep host-specific settings outside this repository.

Track intentional configuration overrides, not copies of upstream defaults. Yazi's small configuration preserves the deliberate choice to show hidden files. `bat/config` selects `Catppuccin Mocha`, automatic paging, and the full display style. `eza` continues to use its defaults.

`Catppuccin Mocha` is built into `bat` 0.25.0 and newer, so no custom `.tmTheme` file is stored in the repository. Run `bat zsh/.zshrc` from the repository root to preview the configured defaults. On older distributions whose packaged `bat` predates 0.25.0, install the upstream `Catppuccin Mocha.tmTheme` into `bat/themes/` locally and run `bat cache --build`.

## Shared agent working preferences

`codex/AGENTS.md` is the single maintained source for global working preferences
shared across non-Claude agent harnesses (Codex, omp, OpenCode, Pi, and
Antigravity). It covers communication rhythm, discussion-before-implementation,
proportional verification, and git/push boundaries (keeping personal GitHub
account `chai-yinfeng` separate from upstream repositories).

Run the idempotent sync script from the repository root to link all global
instruction files, Claude rules/subagent files, and maintained skills:

```bash
./scripts/sync-agents.sh --check   # dry-run check
./scripts/sync-agents.sh           # create missing symlinks and run doctor
```

Use `./scripts/sync-agents.sh --backup` to back up conflicting non-matching
targets before linking, or link the shared instructions manually if needed:

```bash
mkdir -p ~/.codex ~/.omp/agent ~/.config/opencode ~/.pi/agent ~/.gemini/config
ln -s "$PWD/codex/AGENTS.md" ~/.codex/AGENTS.md
ln -s "$PWD/codex/AGENTS.md" ~/.omp/agent/AGENTS.md
ln -s "$PWD/codex/AGENTS.md" ~/.config/opencode/AGENTS.md
ln -s "$PWD/codex/AGENTS.md" ~/.pi/agent/AGENTS.md
ln -s "$PWD/codex/AGENTS.md" ~/.gemini/config/AGENTS.md
```

If global instructions already exist, merge them into the source and replace the
old entry with a symlink; do not keep separately maintained copies. Restart the
corresponding agent session to load updated instructions. Keep project-specific
build commands, tests, and architecture guidance in each repository's own
`AGENTS.md`. Override paths when customized: `CODEX_HOME` for Codex (a
non-empty `AGENTS.override.md` there takes precedence), `OMP_AGENT_DIR` /
`PI_CODING_AGENT_DIR` for omp and Pi, or `~/.gemini/GEMINI.md` if using the
standalone Gemini CLI instead of Antigravity.

## Claude Code working preferences

Claude Code uses its own planner-and-implementer workflow in `claude/CLAUDE.md`
and `claude/agents/implementer.md` (with explicit subagent model selection), so
it is maintained separately from `codex/AGENTS.md`. `./scripts/sync-agents.sh`
links both files automatically; to link manually from the repository root (after
backing up existing files):

```bash
mkdir -p "$HOME/.claude/agents"
ln -s "$PWD/claude/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
ln -s "$PWD/claude/agents/implementer.md" "$HOME/.claude/agents/implementer.md"
```

Edit the tracked files directly so the links stay intact. Claude Code's Edit
and Write tools can require the real target path. Use a stable checkout path
and open a new Claude Code session after changing the global instructions.

## Agent skills

Use `~/.agents/skills` as the single global install directory for personal
skills. Codex, OpenCode V2, Pi, omp, Gemini CLI, and Antigravity discover it
directly. Claude Code uses `~/.claude/skills`; link that path to the shared
directory instead of installing a second copy (if you later need Claude-only
skills, switch from linking the directory to linking individual shared skill
subdirectories). When asking any agent to install a shared skill, specify
`~/.agents/skills/<skill-name>` as the destination. Use a repository's
`.agents/skills` for skills scoped to that checkout.

Because `~/.claude/skills` links to `~/.agents/skills`, tools that scan both
ecosystems (such as omp) may load the same skills twice unless Claude user
skill discovery is disabled (for example, `enableClaudeUser: false` in omp).

This list records the shared skills. Codex-managed built-ins, plugins, and
harness-only skills are outside this setup.

| Skill | Source and install method | Runtime or usage notes |
| --- | --- | --- |
| `archify` | [Archify v3.2.0](https://github.com/tt-a1i/archify/releases/tag/v3.2.0), unpack the release into the shared directory | Requires Node.js 18+. See the pinned install below. |
| `diagnosing-bugs` | [Matt Pocock's skills](https://github.com/mattpocock/skills), install from upstream into the shared directory | |
| `frontend-design`, `pdf`, `pptx` | [Anthropic skills](https://github.com/anthropics/skills/tree/main/skills), install from upstream into the shared directory | See the `pdf` and `pptx` skills for their CLI, Python, and Node dependencies. |
| `gh-fix-ci` | [OpenAI curated skills](https://github.com/openai/skills/tree/main/skills/.curated), install from upstream into the shared directory | Requires an authenticated `gh`. |
| `grill-me`, `grilling` | [Matt Pocock's skills](https://github.com/mattpocock/skills), install both from upstream into the shared directory | In Codex, `$grill-me` is the explicit entry point and delegates to `grilling`. |
| `impeccable` | [Impeccable](https://github.com/pbakaus/impeccable), install into the shared directory following the upstream instructions | Use the launcher from the loaded skill's directory. |
| `playwright` | [Dotfiles](skills/playwright/SKILL.md), link the locally maintained OpenAI skill into the shared directory | Wrapper prefers `playwright-cli` on `PATH` and falls back to pinned `npx`. Optional on headless servers (`--skip-playwright`). |

Set up the links from this repository root using `./scripts/sync-agents.sh`
(pass `--skip-playwright` on headless servers that do not run browser tasks),
or run the manual commands below:

```bash
mkdir -p "$HOME/.agents/skills" "$HOME/.claude"
ln -s "$HOME/.agents/skills" "$HOME/.claude/skills"
ln -s "$PWD/skills/playwright" "$HOME/.agents/skills/playwright"
```

On a fresh machine, install Archify directly into the shared directory.
Keep an existing installation in place unless you intend to replace it.
The old `archify.si` download recorded by the installer is no longer
available; the GitHub release has the same version but is a different build.

```bash
(
  set -e
  skills="$HOME/.agents/skills"
  mkdir -p "$skills"
  if [ -e "$skills/archify" ] || [ -L "$skills/archify" ]; then
    printf '%s\n' "Archify is already installed at $skills/archify"
    exit 1
  fi
  archive="$(mktemp)"
  trap 'rm -f "$archive"' EXIT
  curl -fsSL https://github.com/tt-a1i/archify/releases/download/v3.2.0/archify.zip -o "$archive"
  printf '%s  %s\n' 70e210265c59f24dcbdf2a502ff671104b5454e7ee7d3554aecd86bad32384f5 "$archive" | shasum -a 256 -c
  unzip -qn "$archive" -d "$skills"
  node "$skills/archify/bin/archify.mjs" doctor
)
```

Install the pinned Playwright CLI in the Node environment the agents run with:

```bash
npm install -g @playwright/cli@0.1.25
"$HOME/.agents/skills/playwright/scripts/playwright_cli.sh" --version
```

If there is no compatible browser, run `playwright-cli install-browser` from
an interactive terminal. The wrapper's `npx` fallback may need network access
to install the CLI. Skill installation alone does not install runtime dependencies.

---

## Shell stack

### Current shell architecture
The shell layer is intentionally kept lightweight and explicit.

Current stack:
- `zsh`
- `starship`
- `zoxide`
- `zsh-autosuggestions`
- `zsh-syntax-highlighting`

### Why this setup
This stack was chosen for:
- portability across machines
- low framework coupling
- easier long-term maintenance
- clearer ownership of each layer
- simpler migration into a dotfiles workflow

### Why not Oh My Zsh
Oh My Zsh was tested initially, but the active configuration uses plain `zsh` instead.

Reasons:
- fewer framework-specific assumptions
- easier debugging
- easier migration and repo maintenance
- better transparency around where functionality comes from

The active shell configuration uses Starship and standalone plugins; it does not require Oh My Zsh or Powerlevel10k.

### zsh behavior goals
- minimal and explicit configuration
- readable prompt and command workflow
- command history with duplicate control
- preserve familiar command names with a small set of guarded tool integrations
- plugins used only for clearly scoped functionality
- configuration that remains understandable months later

### Cross-platform shell paths
The `zsh` configuration loads plugin files from the Homebrew prefix on macOS and the common Arch/Ubuntu system locations.

It adds these user-level tool directories to `PATH` only when they exist:

- `$HOME/.local/bin`
- `$HOME/go/bin`
- `$HOME/.cargo/bin`

The shared `.zshrc` first loads the optional `~/.zshrc.local` for host-specific setup such as Homebrew, Conda, NVM, and local proxy functions. It then adds the user-level tool directories above to `PATH` before checking for optional tool integrations.

---

## Prompt and shell UX

### Starship
`starship` is used as the prompt layer because it separates prompt styling from shell logic.

The tracked prompt uses the segmented layout, Git indicators, language modules, and clock styled with the `catppuccin_mocha` palette. The OS module is omitted; a hostname segment appears only in SSH sessions and trims the domain at the first dot. Use a Nerd Font for the icons and separators. This is an editable configuration snapshot, not automatic inheritance: regenerating a preset over this file would discard the hostname customization and palette mapping.

Benefits:
- cross-shell portability
- easier prompt migration
- cleaner separation of concerns
- dedicated config file for appearance and prompt behavior

### zoxide
`zoxide` is initialized with `--cmd cd`, so `cd` handles ordinary paths and history-based directory jumps without requiring a separate `z` command. Use `builtin cd` when the original Zsh builtin behavior is required.

Reason:
- portable and modern replacement for older directory-jump tools
- useful enhancement without changing the core command model too much

### Familiar interactive commands

The shared `.zshrc` aliases `cat` to `bat` (or `batcat` when that is the available executable) and `ls` to `eza`. `cat` therefore uses the tracked bat theme, full display style, and automatic paging. Each integration is enabled only when its tool is installed; otherwise the original command remains available.

Use `command cat` and `command ls` to bypass the aliases, and `builtin cd` to bypass zoxide. These are interactive-shell conveniences, not fully compatible replacements for every native command option. Ordinary non-interactive scripts do not load `.zshrc` and retain their original command behavior. Open a new Zsh session or run `source ~/.zshrc` to load changes in an existing session.


### Autosuggestions and syntax highlighting
These are provided by:
- `zsh-autosuggestions`
- `zsh-syntax-highlighting`

They improve shell usability without forcing a full shell framework.

---

## tmux

`tmux` is part of the baseline terminal workflow.

Role:
- persistent terminal sessions
- safer remote work over SSH
- easier long-running commands
- split-pane and multi-window workflow

Configuration goals:
- stable remote session handling
- readable window and pane navigation
- lightweight base configuration styled with native Catppuccin Mocha colors before adding optional plugins
- compatibility with later Neovim integration

---

## Neovim

The repository's `nvim/` directory contains a LazyVim Starter-based configuration linked to `~/.config/nvim` and sets `catppuccin-mocha` as the active colorscheme (`nvim/lua/plugins/colorscheme.lua`). Neovim 0.12.0 or newer is required; `nvim/lazy-lock.json` records plugin revisions and should be committed.

Language extras are enabled in `nvim/lazyvim.json`: C/C++ (`clangd`), Go (`gopls`), Python (Pyright and Ruff), and Rust (rust-analyzer with Clippy). Lua support comes from LazyVim core. Mason installs configured language servers and selected formatters; Linux arm64 uses the distro-provided clangd because Mason does not provide a compatible clangd binary. Rust tools remain managed by the Rust toolchain.

Conform formats Lua with Stylua, Python with isort and Black, Go with goimports and gofumpt, and Rust with rustfmt. C/C++ uses clang-format on demand; format-on-save remains disabled for those filetypes.

Markdown files render directly in the terminal with `render-markdown.nvim`, including over SSH. Toggle rendering with `<leader>um` (Space, then `u`, then `m`) or `:RenderMarkdown toggle`; no browser is required. See [Neovim notes](nvim/README.md) for editing behavior.

Open code references from Codex with Neovim's built-in `nvim +1626 path/to/file.py` from the shell, `:edit +1626 path/to/file.py` inside the editor, or `gF` on a `path:line` reference in a buffer. Mason manages the compatible `tree-sitter-cli`; let initial parser installation finish to avoid repeated downloads. See [Neovim notes](nvim/README.md) for details.

Neo-tree is intentionally not enabled. Use LazyVim's pickers for search and `<leader>e` (Space, then `e` by default) to open Yazi in a Snacks floating terminal at the project root; it closes and returns to Neovim when Yazi exits.

---

## Yazi

Yazi is the terminal file manager. Its tracked configuration lives in `yazi/` and is linked to `~/.config/yazi`. The repository overrides only `show_hidden = true`; Yazi's built-in defaults provide the remaining settings and keybindings.

The shared Zsh config defines `y` when Yazi is installed. Type `y` to start it; this is a shell command, not a global hotkey or Neovim mapping. Running `yazi` directly also works but does not change the parent shell's directory.

Yazi's default keys are in use: `h/j/k/l` navigate, `.` toggles hidden files, `q` exits and lets the `y` wrapper adopt the current directory, and `Q` exits without changing the shell directory. No custom `keymap.toml` or theme is maintained.

Yazi requires the `file` command for file-type detection. Optional preview features use additional tools such as ffmpeg, 7-Zip, jq, poppler, fd, ripgrep, fzf, zoxide, resvg, or ImageMagick; see the [official installation guide](https://yazi-rs.github.io/docs/installation/) for details.

---

## Package and tool inventory

This section intentionally includes more than the files tracked in the repo.
It documents the tools expected to exist on a fresh system so the configuration in this repository works correctly.

### Core system utilities
- `base-devel`
- `git`
- `curl`
- `wget`
- `file`
- `zip`
- `unzip`
- `man-db`
- `man-pages`

### Shell and terminal tools
- `zsh`
- `starship`
- `tmux`
- `zoxide`
- `zsh-autosuggestions`
- `zsh-syntax-highlighting`

### CLI productivity tools
- `ripgrep`
- `fd`
- `fzf`
- `jq`
- `ast-grep`
- `bat`
- `eza`
- `tree`
- `htop`
- `btop`
- `yazi`
- `uv`
- `gh`

Install CLI executables explicitly with the system package manager; `.zshrc` configures shell behavior but does not install them. `ripgrep` provides the `rg` command. Listing `fzf` here does not enable its optional shell key bindings or completion.

### Editor and editor support
- `neovim`
- `gcc`
- `make`
- `nodejs`
- `npm`
- `python`
- `python-pip`
- `clang`
- `clangd`
- `clang-format`
- `go`
- `rustup`
- `tree-sitter-cli`

### Neovim language tooling

LazyVim/Mason installs the configured language servers and formatters: `lua_ls`, `stylua`, `clangd`, `pyright`, `gopls`, `goimports`, `gofumpt`, `black`, `isort`, and `clang-format`.

The Rust extra expects `rust-analyzer`, `rustfmt`, and `clippy` from the Rust toolchain. C/C++ format-on-save is disabled; `clang-format` is available for manual formatting. Go's staticcheck analysis is enabled through gopls.

### Network and remote access
- `networkmanager`
- `openssh`

### Fonts
- `noto-fonts`
- `noto-fonts-cjk`
- `noto-fonts-emoji`
- `ttf-dejavu`

### Browser
- `firefox`

### Input method stack
- `fcitx5-im`
- `fcitx5-chinese-addons`
- `fcitx5-configtool`

### Machine-local graphics and desktop stack
These are documented for environment reconstruction but are not part of the portable dotfiles layer.

- `nvidia-open`
- `nvidia-utils`
- `nvidia-settings`
- `gnome`
- `gdm`

---

## Example package installation commands

### macOS arm64 (Homebrew)
```bash
brew bundle install --no-upgrade --file=Brewfile
brew bundle check --no-upgrade --file=Brewfile
```

Run these manual commands from the repository root. `Brewfile` is the authoritative macOS package baseline: it declares explicitly selected tools, while Homebrew resolves their transitive dependencies. Installation does not run from `.zshrc`, create configuration symlinks, or enable optional shell integrations. `--no-upgrade` avoids requesting routine upgrades of existing tools; Homebrew may still update dependencies when necessary. Linux installation remains separate from this macOS manifest.

Conda or another environment manager may put its own `jq` before Homebrew in `PATH`. Check `command -v jq`; use `"$(brew --prefix)/bin/jq"` when you specifically need the Homebrew-managed executable. Keep host-specific PATH configuration in `~/.zshrc.local`, not in the shared configuration.

Keep Conda's shell hook available, but disable automatic environment activation on hosts where ordinary terminal work should use Homebrew tools: run `conda config --set auto_activate false` once, outside shell startup. New shells then require an explicit `conda activate <environment>`; use `conda deactivate` in already-open shells to leave an active environment. This is host-local Conda configuration, not a shared dotfile. Keep Conda-owned packages such as `jq` inside their environment rather than deleting their executables to resolve PATH precedence.

### Arch base user environment
```bash
sudo pacman -Syu
sudo pacman -S base-devel git curl wget file zip unzip man-db man-pages
sudo pacman -S zsh starship tmux zoxide zsh-autosuggestions zsh-syntax-highlighting
sudo pacman -S neovim ripgrep fd fzf tree htop btop yazi
sudo pacman -S nodejs npm python python-pip gcc make clang rustup go tree-sitter-cli
sudo pacman -S networkmanager openssh firefox
sudo pacman -S noto-fonts noto-fonts-cjk noto-fonts-emoji ttf-dejavu
```

### Arch Neovim toolchain
```bash
sudo pacman -S clang rust-analyzer
rustup component add clippy rustfmt
```

LazyVim/Mason installs the other configured language servers and formatters; see `nvim/README.md`.

### Ubuntu arm64 VM base user environment
```bash
sudo apt update
sudo apt install zsh git curl wget file zip unzip build-essential
sudo apt install tmux zoxide zsh-autosuggestions zsh-syntax-highlighting
sudo apt install neovim ripgrep fd-find fzf tree htop btop
sudo apt install nodejs npm python3 python3-pip python3-venv pipx
sudo apt install clang clangd clang-format clang-tidy golang-go
```

The locked nvim-treesitter revision requires Neovim 0.12.0 or newer, even though LazyVim itself supports older versions. Check `nvim --version`; Ubuntu 26.04 currently provides 0.11.6, which does not satisfy this lockfile. Use a compatible stable Linux arm64 release from the [official downloads](https://github.com/neovim/neovim/releases/latest).

For a system-wide upstream installation, download and verify the official archive, then install it under a versioned `/opt` directory. For example, with the verified 0.12.6 archive in the current directory:

```bash
sudo mkdir -p /opt/neovim-0.12.6
sudo tar -xzf nvim-linux-arm64.tar.gz -C /opt/neovim-0.12.6 --strip-components=1
sudo ln -s /opt/neovim-0.12.6/bin/nvim /usr/local/bin/nvim
rehash # in Zsh; use hash -r in Bash
command -v nvim
nvim --version
```

Inspect an existing `/usr/local/bin/nvim` before replacing it. The version above is an installation example, not a global version pin. `/usr/local/bin/nvim` selects the upstream installation while `/usr/bin/nvim` remains owned by APT; do not overwrite APT-managed files or add the download directory to PATH. To revert, remove only the upstream symlink after verifying its target. Future upstream upgrades must be installed explicitly; APT does not update `/opt/neovim-*`.

Install `starship` from the distro package if available, or from the upstream installer when the Ubuntu repository does not provide a current package.

On Ubuntu, `fd` is usually installed as `fdfind`.
If a tool expects the `fd` command, add a user-local symlink:

```bash
mkdir -p "$HOME/.local/bin"
ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
```

On Ubuntu 24.04, the `bat` package provides `batcat`, not `bat`. Use `batcat` directly or create a user-local `bat` symlink if a configured tool requires that name. Check package availability and versions for the target Ubuntu release before adding `eza` or `ast-grep`; do not copy Homebrew formula names blindly into APT commands.


### Ubuntu arm64 Yazi
Use the official [Yazi APT repository](https://yazi-rs.github.io/docs/installation/) for arm64:
```bash
curl -fsSL https://yazi-rs.github.io/builds/yazi-keyring.gpg | sudo tee /usr/share/keyrings/yazi-keyring.gpg >/dev/null
echo 'deb [signed-by=/usr/share/keyrings/yazi-keyring.gpg] https://yazi-rs.github.io/builds/ stable main' | sudo tee /etc/apt/sources.list.d/yazi.list >/dev/null
sudo apt update && sudo apt install yazi
```

### Ubuntu arm64 Neovim language tooling
Install `clangd` with APT. On Linux arm64, the Neovim configuration disables Mason management for clangd and selects `/usr/bin/clangd` when present, preserving LazyVim's command-line flags. Other platforms keep Mason management. LazyVim/Mason installs the other configured language servers and formatters. Rust tools remain tied to the Rust toolchain:
```bash
rustup component add rust-analyzer clippy rustfmt
```

### Input method stack
```bash
sudo pacman -S fcitx5-im fcitx5-chinese-addons fcitx5-configtool
```

### Machine-specific desktop and GPU stack
```bash
sudo pacman -S nvidia-open nvidia-utils nvidia-settings
sudo pacman -S gnome gdm
```

---

## Configuration notes

### git
Git is configured as part of the portable user environment.
Global identity and editor behavior belong in the repo; host-specific credential state does not.

### zsh
The shell is intentionally configured without a large external framework.
Prompt logic, history behavior, completion-related enhancements, and shell usability are kept explicit.

### starship
Starship owns prompt rendering and should remain separate from shell logic.
Prompt theme and styling belong in `starship.toml`, not in ad hoc shell code.

### tmux
tmux should remain a lightweight but reliable terminal multiplexer layer.
Its configuration should prioritize readability, persistence, and clean navigation before adding more advanced plugin-based features.

### neovim
LazyVim provides the plugin baseline; user-specific options and plugins live under `nvim/lua/config/` and `nvim/lua/plugins/`. Keep `nvim/lazy-lock.json` under version control; Neo-tree is intentionally disabled in favor of Yazi for terminal file browsing.

### input method
Input method support is part of the system baseline when Chinese input is needed, but the actual portable boundary remains the same:
package and environment expectations can be documented here, while local desktop/session quirks remain outside the repo.

---

## Local-only items not committed here

These are intentionally excluded:

- `~/.ssh/`
- local SSH config on macOS
- SSH private keys
- shell history files
- generated zsh completion cache such as `~/.zcompdump*`
- machine-specific hostnames, IP addresses, and aliases
- `~/.zshrc.local` and other host-specific shell settings
- desktop/session power management state
- plugin download directories and runtime caches
- Neovim plugin state under `~/.local/share/nvim`
- Neovim cache/state under `~/.cache/nvim` and `~/.local/state/nvim`

---

## Bootstrap philosophy

This repository includes a macOS package manifest, but is not a full machine bootstrap system.
Instead, it serves as:

1. the canonical source for portable user-level config
2. the reference list of packages and tools expected on the machine
3. the rebuild checklist for recreating the development environment on macOS or supported Linux hosts

A typical rebuild flow is:

1. clone this repository
2. install required system packages (on macOS, use the Brewfile commands above)
3. symlink standard configuration paths, including `~/.config/nvim` and `~/.config/yazi`, to the tracked files so repository edits take effect directly
4. keep host-specific shell settings in `~/.zshrc.local`
5. verify shell, prompt, tmux, and editor behavior

---

## Tool version policy

System package managers own globally installed tool versions; shared dotfiles do not pin them. Update selected Homebrew packages with `brew upgrade <formula>` or all outdated formulae with `brew upgrade`. Do not run upgrades automatically from shell startup.

When a project requires a specific toolchain version, record that requirement at the project level rather than hard-coding a global version in shared shell configuration.

## Maintenance guidelines

When adding or revising configuration:
- keep the portable vs machine-local boundary explicit
- prefer small, understandable changes
- avoid storing anything secret or infrastructure-specific
- update this README whenever a new tool becomes part of the expected baseline
- document package requirements whenever a tracked config depends on them

---

## Summary

This repository is the portable user-configuration layer for a macOS arm64 development environment, with basic compatibility for an Arch desktop and an Ubuntu arm64 VMware VM.

It documents:
- what is tracked
- what is intentionally excluded
- which tools the environment depends on
- how shell, terminal, and editor configuration are organized
- how to rebuild the same user environment on another machine

The repository should remain readable enough to function both as configuration storage and as operational documentation.
