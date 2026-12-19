# AGENTS.md

Technical reference for AI coding assistants working in this repository.

## Purpose

This repo bootstraps a personal development environment on Arch Linux, Fedora
42+, and Ubuntu 24.04+. It uses GNU Stow for dotfile symlinking and a single Bash
script (`setup.sh`) for installation.

It supports both native Linux and WSL2 environments. The base install flow is
shared across both; WSL-specific behavior must stay behind runtime detection or
live in `docs/setup_wsl.md`.

## Repo structure

```
dotfiles/
├── setup.sh                  # Main bootstrap script
├── Makefile                  # Stow link/unlink targets
├── docker/                   # Container test harness
│   ├── compose.yml           # Arch, Fedora 42+, and Ubuntu 24.04 test containers
│   ├── Dockerfile.runtime    # Arch and Rocky Linux 9 runtime fixtures, without setup.sh
│   ├── runtime.sh            # Shared local/CI offline runtime container entrypoint
│   ├── Dockerfile.arch
│   ├── Dockerfile.fedora
│   ├── Dockerfile.ubuntu
│   ├── run.sh                # Drop into a test container
│   └── test.sh               # Recreate and validate a setup profile
├── docs/                     # Project documentation and backlog
│   ├── INBOX.md              # Triage intake — process and clear regularly
│   ├── backlog.md            # Deferred ideas and planned features
│   ├── plans/                # Detailed implementation plans
│   │   └── archive/          # Completed plans kept for reference
│   ├── packages.md           # Explicitly installed Arch packages and why; the only package list
│   ├── setup_hyprland.md     # Arch desktop setup, migration, and customization
│   ├── setup_wsl.md          # WSL2-specific setup notes
├── scripts/                  # Repo-only utilities: theme generator, palettes, templates, misc scripts
│   ├── check.py              # Shared local/CI static, shell, editor, toolchain and runtime entrypoint
│   ├── prepare-test-fixtures.py # Explicit networked fixture preparation into a disposable directory
│   ├── install-tmux-plugins.sh # Pinned workstation recovery plugins; preserves existing checkouts
│   ├── test-fixtures.json    # Tool and shell-framework fixture versions (plugins use lazy-lock.json)
│   ├── test-runtime.py       # Actual Zsh/Oh My Zsh, tmux config and theme-switch workflows
│   ├── generate-themes.py    # Render palettes x templates into theme packs (generate/check)
│   ├── configure-hyprland.sh # Preserve local entrypoint and opt into tty1 autostart
│   ├── test-hyprland-bootstrap.py # Isolated bootstrap and login-guard checks
│   ├── test-tmx.py           # Isolated Zsh/Bash session/local-hook checks with private tmux sockets
│   ├── test-server.py        # Server Bash, private overrides, Stow, and tmux runtime checks
│   ├── test-br.py            # Isolated Zsh brightness read/set checks with mocked ddcutil
│   ├── test-nvim.py          # Shared editor, local settings, clipboard, plugins, and LSP fixtures
│   ├── test-nvim-sessions.py # Periodic editor snapshots and abrupt restart recovery
│   ├── test-nvim-project-tools.py # Real project-local Prettier/ESLint and forbidden-fallback checks
│   ├── palettes/             # One JSON palette per theme
│   └── templates/            # One template per fragment (per-theme overrides supported)
└── packages/                 # GNU Stow package sources
    ├── bashrc-server/.bashrc # Minimal Bash config for servers
    ├── readline/.inputrc     # Shared Bash keybindings for workstation and server shells
    ├── vim-server/.vimrc     # Minimal Vim config for servers
    ├── zshrc/               # .zshrc startup + .config/zsh feature modules (Git, tmx, helpers, FZF, pacman)
    ├── zprofile/.zprofile    # Login shim PATH and opt-in Arch tty1 Hyprland autostart
    ├── tmux-server/.tmux.conf # Server tmux config; new panes/windows inherit cwd
    ├── tmux/                # Workstation tmux config; cwd inheritance, RGB, and recovery loading
    ├── nvim/.config/nvim/    # Shared editor with optional project-local Prettier/ESLint
    ├── mise/.config/mise/    # Shared Node pin and stable editor/CLI baseline (including eza)
    ├── tealdeer/.config/tealdeer/ # tldr downloads use the system trust store
    ├── foot/.config/foot/    # Foot terminal config
    ├── themes/.local/        # Theme packs (including tmux modes/menus) plus theme-set, swaybg-current, and foot-reload
    ├── gtk/.config/          # GTK3 and GTK4 theme settings
    ├── hypr/                # Hyprland Lua config, custom Swedish (US) keymap, activity-based media controls, the snippet-type picker, the `keep-awake` hypridle toggle, and session systemd units (cliphist, swaybg)
    ├── waybar/.config/waybar/
    ├── wofi/.config/wofi/
    ├── mimeapps/.config/mimeapps.list # Default applications (Firefox as browser)
    ├── mako/.config/mako/
    ├── opencode/.config/opencode/  # Opt-in commands (/pr, /commit), agents, MCP, permissions, watcher
    └── claude/.claude/            # Opt-in assistant configuration
```

## Stow package convention

Each dotfile package is a directory directly under `packages/`. Its internal
layout mirrors the structure expected under `$HOME`. For example:

```
packages/bashrc-server/.bashrc  → stowed to ~/.bashrc
packages/vim-server/.vimrc      → stowed to ~/.vimrc
packages/zshrc/.zshrc           → stowed to ~/.zshrc
packages/nvim/.config/nvim/     → stowed to ~/.config/nvim/
```

The default workstation packages are stowed to `$HOME` via `make stow`:
`zshrc`, `zprofile`, `readline`, `tmux`, `nvim`, `themes`, `mise`, and `tealdeer`.
Optional `opencode` and `claude` configuration can be added with
`STOW_INCLUDE = opencode claude` in an ordinary, untracked
`${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/local.mk`. Includes are additive
for `make stow`, `make restow`, and `make unstow`; removing an include does not
remove existing links. Never Stow or commit the local file. The `claude` package
does not link `settings.json`: Claude Code rewrites it whenever a setting changes,
so `make stow`/`restow` run `scripts/setup-claude-settings.py`, which merges the
tracked baseline `packages/claude/settings.base.json` into a real, machine-local
`~/.claude/settings.json` (baseline keys win; keys the app wrote, such as `theme`,
are kept; an old link into the repo is replaced). Edit shared settings in the
baseline and re-run `make restow`. Claude Code reads
user MCP servers from `~/.claude.json`, not `settings.json`, so run
`scripts/setup-claude-mcp.sh` to register the Playwright servers (pass
`--headless-only` on servers; without a display it skips the headed one anyway) (opencode reads
its servers from the stowed `opencode.jsonc`). On Ubuntu 24.04+ servers, Playwright's
Chromium needs an AppArmor profile for its sandbox; run
`scripts/install-playwright-apparmor.sh` as the login user (it calls `sudo`). Desktop and server
targets retain their separate package groups. Both groups include `readline`:
its `.inputrc` retains system Readline settings and binds Alt+K to clear-screen
in Bash, including occasional workstation Bash shells. Zsh binds it separately.
Zsh's optional `ddcutil` helpers `br`, `br1`, and `br2`
read current/max brightness without arguments and set it with a value; `br`
targets both displays, while `br1`/`br2` target one each.
The shared `nvim` profile provides LSP/snippet/path/buffer
completion, Git indicators, selected Treesitter highlighting, search/tree,
themes, status line, key hints, pairs/surround, and safe tmux navigation.
Ctrl+arrows resize editor splits; tmux pane resizing keeps prefix+Ctrl+arrows.
`<leader>fe` toggles the tree and `<leader>fE` reveals the current source file
without closing an open tree. Explicit `<leader>fy`/`<leader>fY` copies use the
system clipboard provider for absolute/cwd-relative paths, preserving spaces
and Unicode without a trailing newline. Unnamed and special buffers are skipped.
The tree-local `<leader>ff`/`<leader>fg` mappings use Telescope file finding/live
grep with the selected directory as picker cwd (a file selects its parent).
Global cwd stays unchanged. Both pickers open results in an editing window,
preserving the tree. Default tree mappings and project-wide searches outside
the tree remain available.
`features.format_on_save` enables project-local Prettier through Conform;
`features.eslint` enables project-local ESLint CLI diagnostics through pinned
nvim-lint on open/save. Both default off. Diagnostics never apply fixes.
`features.session_recovery` opts a machine into Resession snapshots every
`session_save_interval` seconds (default 60, valid range 1–3600). Bare interactive
Neovim resumes its snapshot; explicit file/directory arguments, stdin, headless
jobs and `-S` sessions are not automatically restored. Snapshots use stable tmux
socket/session-name/window-index/pane-index identities, or the startup directory
outside tmux. An exclusive owner lock prevents concurrent writers; dead-process
and previous-boot locks are reclaimed. State stays under
`stdpath("data")/dotfiles/recovery`, outside the checkout. Writes use an fsynced
temporary file and atomic replacement. `:SessionSave`, `:SessionRestore` and
`:SessionStop` control recovery without adding mappings. Empty/special-only
sessions do not overwrite useful snapshots. Restore errors stop automatic saves;
unsaved buffer text is still the responsibility of swap recovery.
Executable discovery stops at the repository root (or nearest package outside
Git) and supports hoisted dependencies. Missing tools skip the integration.
Never add global/PATH, Mason, mise, `npx` auto-download, or LSP fallbacks for
project formatters/linters such as Prettier and ESLint. Project configuration,
plugins, parsers, and ignore rules belong to the project's dependency workflow.
Do not enable the optional ESLint language server; use `features.eslint`.
Other filetypes have no implicit save formatter, including the former
Lua/Python and generic LSP fallbacks.
`format_timeout_ms` defaults to 3000 and accepts local integer overrides from
1 to 60000. A failure or timeout preserves the buffer and never changes tools.
It has no assistant completion provider or separate Git command plugin.
Telescope 0.2.1 is pinned for native Treesitter previews; do not revert to the
0.1.8 previewer, which calls APIs removed by the supported Treesitter rewrite.
The `mise` package defaults to Node `lts` and selects
latest stable Aqua releases of Neovim, Bat, eza, Tealdeer, Lazygit, fastfetch,
ripgrep, fd, and fzf. A machine may override Node or add optional tools with an
ordinary, untracked `~/.config/mise/config.local.toml` (for example, `node = "24"`
or `"aqua:astral-sh/uv" = "latest"`).
Do not Stow that file or change the shared default for a machine-local preference.
Project version files still override either global default.
`.zshrc` also sources an ordinary `~/.zshrc.private` at the end for local
environment overrides. Keep that file outside the repository; never Stow or
commit its contents.
Shared interactive features live in `packages/zshrc/.config/zsh/`: helpers,
tmx, Git, worktrees, commit suggestions, FZF, and pacman (`pkgs` with `--recent`/`--undocumented`/`--help`, and a `sudo` wrapper that reports undocumented packages after `pacman -S/-U`). `.zshrc` sources them explicitly
after Oh My Zsh, relative to its resolved entrypoint so existing Stow links work
before restowing. Keep startup ordering visible and private overrides last.
Oh My Zsh initializes completion once after setting plugin paths; do not run
an earlier `compinit` or disable its audits. Login/interactive startup adds mise
shim PATH entries directly (respecting its data/shim and XDG overrides), then
interactive Zsh performs one full mise activation. Keep its initial environment
hook: deferring it only to improve an exit benchmark changes first-command behavior.
Zsh's `gst` includes the branch header. Zsh and server Bash `gcm` prefer a valid
cached main/master `origin/HEAD`, otherwise the sole local/origin main/master
branch. They check out the local branch or create its origin-tracking branch,
without contacting the remote. Ambiguity fails before checkout; checkout errors
never trigger a fallback to another branch. Re-sourcing replaces the old alias.
Zsh's `gcb <branch-name> [description]` creates and switches to a new branch from
the cached `origin/main` or `origin/master`, preferring a valid cached
`origin/HEAD` hint.
It uses `--no-track`, never fetches, and refuses ambiguous or missing trunks.
An optional description is saved to local Git config only after creation succeeds;
write failures report an error without removing the new branch. `gbdesc [branch]`
prints a description (current branch by default) and `gbdesc -e [branch]` edits
it. `gbf` searches descriptions (hidden from the list, which right-aligns the
last-edited time) and previews them above recent commits. Bare Zsh `gb` lists branches with aligned first-line descriptions,
preserving Git's markers, colors and latest-commit ordering. With arguments it
delegates to the existing sorted `git branch` interface unchanged.
`gbclean [--delete]` previews local branches merged into cached origin/main or
origin/master, using the same cached-default selection as `gcb`. It never fetches
or detects squash merges. It skips main/master/develop and all checked-out
worktree branches. Deletion uses `git branch -d`, never forces, and stops if Git's
additional upstream/HEAD safety check refuses a candidate.
`gbclean --interactive` separately reviews ticket-ID matches (`[A-Z]+-[0-9]+`, any prefix such as a SAFe train) between
branch names (including suffixed variants) and cached trunk commit titles,
case-insensitively with exact ID boundaries. Matches are only hints, never proof
of merging. Review defaults to keep; inspect shows a labeled trunk-to-branch tip
diff. Marking branches never deletes during review. The final summary requires an
explicit `y`/`Y` to force-delete the selected local branches; `--delete` is not
needed and never bypasses confirmation. Quit/EOF during review cancels everything;
Enter, no, or EOF at confirmation also deletes nothing. All selected tips and
worktree checkouts are rechecked before deleting; Git's worktree protection remains.
`gmm` fetches origin, refreshes its HEAD
reference from the remote, and merges that default branch when named `main` or
`master`. Fetch/default-branch lookup failures stop the merge; other names are
rejected. `gwl` lists worktrees with each branch's first description line; `gwc [name|branch|path]`
enters a registered worktree root (fzf picker without arguments).
`gwa [--no-cd] <directory-name> [branch]` reuses a local branch, tracks its matching
origin branch, or creates from already-fetched `origin/main` or `origin/master`
without an upstream. It prefers a valid cached `origin/HEAD` main/master hint;
otherwise a single available trunk is used. Ambiguous/missing trunks fail before
creating a branch or worktree. `gwa` does not fetch or query the remote.
It enters the new worktree by default. Destinations default to siblings of the
original checkout; an ordinary per-repository `dotfiles.worktreeDir` Git setting
can override the parent (relative values resolve from the original checkout).
`gwr [--no-cd] <name|branch|path>` keeps branches and never forces removal. It
moves out of the target to the original checkout, restoring cwd on failure;
`--no-cd` refuses removal from inside the target.
`gwm [--no-cd] <name|branch|path> <new-name|path>` moves/renames a linked worktree,
keeping its branch, edits, untracked files, and installed dependencies. A bare new
name stays beside the source; explicit paths resolve from the current cwd. It
never overwrites destinations or forces Git's locked/submodule restrictions.
From inside the source, it follows the move preserving the relative subdirectory
and restores cwd on failure; `--no-cd` refuses from inside. Other shells/editors
are not relocated, and path-dependent caches may need rebuilding.
The shared Zsh `tmx` command lists sessions when called without arguments;
`tmx <name> [directory]` attaches/switches or creates in the supplied directory
(current directory by default). New sessions have one window/pane unless an
ordinary, untracked `${XDG_CONFIG_HOME:-$HOME/.config}/tmx/init.zsh` hook customizes
them. The hook runs in a separate `zsh -ef` process with session/window/pane IDs
and the absolute directory as arguments; it never runs on reattachment. No
editor or assistant is launched by shared code. Never Stow the local hook.
The server Bash `tmx` follows the same behavior with an ordinary, untracked
`${XDG_CONFIG_HOME:-$HOME/.config}/tmx/init.bash` hook, run in a separate
`bash --noprofile --norc -ef` process with the same arguments. Server Bash also
sources an ordinary `~/.bashrc.private` at the end for machine-local overrides.
Never Stow or commit either file. Server Git aliases cover status, navigation,
and pulling, not commit/push shortcuts.
Workstation tmux enables five-minute Resurrect/Continuum snapshots, with manual
prefix+F6 restore, no manual-save shortcut, pane-content capture, automatic restore,
or tmux autostart. Slim/full setup runs `scripts/install-tmux-plugins.sh`, which
pins new installations and never updates/resets existing plugin paths. Limited
machines can run that installer independently. Plugins and snapshots retain
`~/.local/share/tmux/plugins` and `~/.local/state/tmux/resurrect`; never move or
delete existing recovery state. The minimal server profile is unchanged.
Workstation tmux sources an ordinary, untracked `~/.tmux.conf.local` after its
theme/defaults and then quietly sources `~/.config/tmux/dotfiles-recovery.conf`
to load installed plugins. `theme-set` reapplies both after a successful theme
reload. Keep local settings idempotent and never Stow the local file. Missing
plugins/fragment are nonfatal; startup/reloads never install software. Existing
manual plugin blocks remain usable during pull/restow; remove redundant local
settings/loads after restow, preserving intentional overrides. Setup and cleanup
are documented in `docs/setup_wsl.md` for both native Linux and WSL.
Neovim is managed through mise, not Bob. It uses one `nvim` Stow package;
machine-local options live in an ordinary untracked `~/.config/nvim/local.lua` (respecting
`XDG_CONFIG_HOME`). Server maps merge, parser lists replace defaults, and
`server_options` supplies per-server overrides. Never Stow the local file.
The shared editor targets Neovim 0.12+. The baseline selects available `ts_ls`,
`cssls`, `yamlls`, `bashls`, and `lua_ls` servers, with Azure Pipelines YAML
schemas and Neovim runtime types for LuaJIT. LuaLS formatting and telemetry are
disabled. Mason installs servers/ShellCheck only on
explicit request; `:InstallParsers` installs explicitly selected parsers.
Treesitter uses the supported main-branch API, eager loading, native highlighting,
and the separate `stdpath("data")/treesitter-v2` parser/query root. Plugin updates
run `:TSUpdate` for existing parsers; startup never installs parsers. An old
installed legacy plugin stays dormant but remains in Lazy's update list until
an explicit `:Lazy update nvim-treesitter` and restart, keeping incompatible
query handlers out of Markdown hover windows. Restart before updating to load
that guard rather than hot-reloading a mix of legacy and supported modules.
Parser builds need standalone tree-sitter CLI 0.26.1+, curl/tar and a C compiler.
Do not add its current Aqua binaries to the shared mise baseline: Linux x86_64
0.26.1/0.27.1 require glibc 2.39, incompatible with RHEL 9's 2.34. CLI installation
is machine-local; Cargo source builds remain unverified on the target machine.
The CLI is not a runtime dependency.
There is no automatic parser/server installation, shell formatting, or default
format-on-save. Formatting, ESLint diagnostics, and Markdown preview are separate opt-in
features. Lazy bootstraps and installs missing editor plugins, without update
checks or project-local plugin specs. Pins come from the tracked `lazy-lock.json`;
runtime lockfile/cache/state live under `stdpath("state")/dotfiles`. Plugin and
Mason roots remain `stdpath("data")/lazy` and `/mason`. Do not automatically
clean, migrate, or remove existing user data. For installations using the old
`nvim-work` package, unstow it before pulling its removal, then link `nvim`.
Basic editing survives bootstrap failure. Theme
selection follows `theme-set` with Everforest/Habamax fallbacks; real Windows
clipboard behavior still needs manual verification. `make stow-hyprland`
additionally links the desktop group: `foot`,
`hypr`, `waybar`, `wofi`, `mako`, and `mimeapps`. It does not install software or enable
autostart; `setup.sh --hyprland` handles those steps. General Stow operations
do not remove existing desktop links. The `themes` package
also supplies tmux selector, copy-mode, menu, and popup styles. The `hypr` media
bindings use `playerctl` and `playerctld` to control the most recently active
player. The `hypr` package also supplies a Swedish (US) keymap with
`Right Alt + E` for é and `Right Alt + Shift + E` for É. `SUPER+S` opens a
wofi picker that types the chosen snippet from the untracked
`~/.secrets/snippets` (`key=value` lines) via `snippet-type` and `wtype`.
`SUPER+F1` lists every bind that has a `description` in `dotfiles.lua` through the
`keybinds` script, so give new binds one. Apps use the `SUPER+SHIFT` layer.
Server packages use
`make stow-server`. The external-theme dependent `gtk` package is opt-in via
`make stow-gtk`.

The `themes` package installs static assets under
`~/.local/share/dotfiles/themes` and the `theme-set` command under
`~/.local/bin`. Each theme pack holds one native fragment per supported
component (`foot.ini`, `tmux.conf`, `nvim.lua`, `waybar.css`, `hyprland.lua`,
`wofi.css`, `mako.conf`, `swaybg-color`, `wallpaper-name`, `colors.toml`,
`claude.svg`, the themed Claude logo used by the ai-usagebar Waybar pill);
application base configs keep layout
and behavior and import only their fragment through the runtime `current` path.
`theme-set` validates a pack completely before switching and swaps the symlink
atomically. It also links `~/.local/state/omarchy/current/theme` to `current`
(skipped with a warning if a real directory is there), because the optional
ai-usagebar Waybar widget reads its palette from `colors.toml` at that path. Theme selection is runtime state at
`~/.local/state/dotfiles/theme/current`; it must not be stored in the worktree.

The `scripts/` directory is a repo-only utility — it is NOT stowed. Theme
fragments are generated from the JSON palettes in `scripts/palettes/` and the
templates in `scripts/templates/` with `scripts/generate-themes.py`. Use
`make themes-generate` after editing a palette or template and
`make themes-check` to verify checked-in fragments are current.

Theme reloads are independent and best-effort. tmux, Waybar, Mako, Hyprland,
wallpaper, and running Foot terminals update immediately where available;
Wofi and new Foot instances load the selection at launch. Neovim reloads on
focus or with `:ReloadTheme`. A failed application reload does not revert the
validated selection.

## setup.sh design principles

- **Single entrypoint**: `bash setup.sh [--server | --slim | --full] [--hyprland] [--update]`
- **Idempotent**: Every step is guarded with `command -v`, `[ -d ]`, or `[ -f ]` checks. Safe to run multiple times.
- **OS detection**: Detects Arch (pacman), Fedora (dnf), or Ubuntu/Debian (apt) via `/etc/os-release`. Fails clearly on unsupported distros.
- **WSL2 awareness**: Detects WSL2 via `/proc/version` for logging, native-only desktop validation, and the existing Fedora container-tooling guard. No WSL-specific package installation branches.
- **Server profile**: `--server` is Bash-first and intended for remote/headless systems. It installs only minimal operational tooling and server-specific dotfiles.
- **Non-fatal optional packages**: Each optional package in `--full` is installed with `|| warning` so a single missing package does not abort the run.

Full native Fedora installs Podman, Docker-compatible CLI support, and Compose;
WSL Fedora's container setup remains documented in `docs/setup_wsl.md`.
The full profile installs the declared mise tools on all supported distros;
it does not install overlapping distro packages, nvm, Bob, or the Python tldr
client. The slim/server profiles do not install the mise toolset. Existing
installations are retained; no migration removes user binaries or npm globals.
Stow, tmux, htop, and shell frameworks keep their existing installers. eza is
part of the shared mise baseline; uv and llm (with its llm-openrouter plugin)
are machine-local entries in `config.local.toml` and are not installed by setup. RHEL is not supported
by `setup.sh`; limited RHEL machines use
direct Stow and `mise install` with their existing system tools. GNOME keybindings are
applied only when supported, including the Swedish (US) layout (`se+us`):
Right Alt + `[`, `;`, and `'` produce å, ö, and ä.

## Environment policy

- Support both native Linux and WSL2.
- Keep the default setup portable across both environments.
- Do not apply WSL-specific behavior unless runtime WSL detection confirms it.
- Do not add WSL-specific install branches to `setup.sh`.
- Put WSL-only quirks in guarded dotfiles or in `docs/setup_wsl.md`.
- Do not apply WSL-only workarounds on native Linux.

## Hyprland policy

- Native Arch Hyprland is supported through opt-in `--hyprland`, combined with
  slim/full. Reject server, non-Arch, and WSL combinations before installation.
- Fedora workstation with Hyprland is unsupported. Do not add compatibility
  workarounds for that combination; general Fedora workstation/server support
  remains unchanged.
- Hardware preparation belongs to the user: never provision GPU drivers,
  firmware, kernel modules, boot settings, or audio/Bluetooth system stacks.
- Keep shared configs hardware-neutral. Machine-specific GPU and monitor
  overrides belong in the local `~/.config/hypr/hyprland.lua` entrypoint.
- `scripts/configure-hyprland.sh` preserves existing entrypoints, creates the
  local `~/.local/state/dotfiles/hyprland/autostart` marker, and attempts a user
  daemon reload. It must not start a desktop or session services during setup.
- `.zprofile` requires that marker for guarded Arch tty1 autostart. Unlinking
  packages does not remove local preferences; re-running `--hyprland` opts in.
- Keep startup, migration, customization, and optional GTK theme instructions
  in `docs/setup_hyprland.md`. Keep the desktop package list and each package's
  reason in `docs/packages.md`, matching the `pacman` call in `setup.sh`. External GTK installation is not automated.

## Repository visibility

- This repository is public.
- Describe deployment targets by platform or constraints, such as "limited
  machine" or "Arch workstation". Keep employment and personal-device context
  out of documentation, commit messages, and pull request titles/descriptions.
- Never commit secrets, tokens, private keys, machine-specific credentials, or
  sensitive hostnames/IPs.
- Prefer placeholders, environment variables, or local untracked files for
  sensitive configuration.
- Be careful with command examples and captured output so they do not expose
  secret material.

## What not to do

- Do not put dotfiles outside of a stow package directory.
- Do not reintroduce Ansible or any external orchestration tool.
- Do not add WSL-specific logic to `setup.sh` — WSL quirks belong in `docs/setup_wsl.md` and in the dotfiles themselves when guarded by runtime detection.
- Do not stow `scripts/` — it is intentionally a repo-only utility.
- Do not hardcode UIDs or usernames — use `$USER`, `$HOME`, `$(whoami)` where needed.
- Do not proactively create documentation files (*.md) or README files unless explicitly requested by the User. Always check `docs/INBOX.md` for incoming triaged work, then `docs/backlog.md` for planned features or pending implementation plans.
- Do not run `make stow`, `make unstow`, `make restow`, `setup.sh`, or any command that modifies system state or symlinks without explicit user confirmation.

## Maintenance

- When adding/removing a Stow package or changing its purpose/default selection,
  update:
  - The brief `What's included` table in `README.md`, only if its overview changes
  - The repo structure tree in `AGENTS.md`
  - The stowed packages list in `AGENTS.md`

### README minimalism

- Keep `README.md` a short landing page (roughly 150–200 lines), not a manual,
  changelog, migration log, or verification report.
- Include only the current purpose, supported platforms, installation, package
  overview, essential everyday commands, and links to further details.
- Change it only when that overview or essential usage changes. Routine settings,
  implementation changes, and tests do not need README additions.
- Prefer replacing or shortening existing text over appending sections. Link to
  existing references or source for advanced settings; do not duplicate them.
- Omit historical comparisons, removed features, rollback narratives, exhaustive
  examples, internal mechanics, and machine-specific test results.
- Mention a necessary warning once, beside the relevant command. Do not repeat
  Stow dry runs or conflict caveats throughout the file.
- Do not relocate discarded text wholesale or create new docs just to preserve it.

## Testing

Strategy: prioritize existing-installation workflows on Arch and EL9 over fresh
provisioning. Use real applications with tracked configuration in disposable
homes; mock external devices/services. Run the affected component's baseline and
add a focused regression only when it catches a meaningful user-visible failure
that baseline misses. Avoid duplicated configuration values, upstream algorithm
tests, coverage quotas, and a test-per-function rule.

`make check` runs syntax and theme consistency checks. Prepare fixtures explicitly
with `python3 scripts/prepare-test-fixtures.py /absolute/empty/directory`; this is
the networked phase and must not target the real home. Then use
`python3 scripts/check.py shell|editor|toolchain|runtime --fixtures /absolute/directory`
(choose one suite). `make check-runtime FIXTURES=/absolute/directory` runs all runtime
suites. Missing tools and stale fixtures are failures, not successful skips.
Preparation requires Linux x86_64, Python 3.11+, Git, curl, tar/xz, make, and a C
compiler. Runtime checks also require Zsh, tmux, Stow, ripgrep, fzf, and ShellCheck.
Versions come from `scripts/test-fixtures.json` (including an exact Node fixture
independent of the shared LTS default) and
`lazy-lock.json` for editor plugins/grammars; tmux recovery pins come from
`scripts/install-tmux-plugins.sh`. Use a new empty fixture directory when
these inputs change. Do not replace local tests with CI-only commands or
silently omit expensive coverage.

GitHub Actions runs static checks on every PR and configuration-triggered runtime
jobs in Arch and Rocky Linux 9 containers, plus a weekly compatibility run. Runtime
checks run as an ordinary user, offline, against a read-only checkout. The same
jobs are available via `bash docker/runtime.sh arch|rhel9 [suite]` (choose a distro).
Bootstrap CI runs Fedora slim for setup/linking changes, with other combinations
available through manual dispatch. GitHub CI has passed both runtime images and
Fedora slim bootstrap (two setup runs). Other fresh-install profiles and actual
desktop sessions are not established by those results.

The runtime baseline covers the actual workstation tmux config (the focused tmx
suite intentionally uses a minimal config), real Oh My Zsh completion/plugin
initialization (the mise/helper suites use stubs), and theme selection including
rejection/reload failures. Real pinned recovery plugins cover legacy local block
cleanup, repeated/theme reloads, removal of the old F5 save binding, F6 restore,
autosave, and installation preserving existing checkouts/snapshots against
offline local Git remotes.
Editor startup scenarios can be rerun with
`scripts/test-nvim.py ... --scenario NAME`; its summary explicitly states optional
coverage. The prepared editor suite supplies plugins, LSPs and selected parsers.

Hyprland verification status: isolated checks pass, and migration on the
existing Arch workstation has been smoke-tested through a logout/login.
Neither a fresh `setup.sh --hyprland` installation nor its Arch container
installation check has been run. Fresh-install verification is deferred until
the next Arch installation. Do not describe the full bootstrap as validated
based on the existing-session migration check.

Use the provided Docker/Podman containers for clean environment testing:

```bash
bash docker/test.sh -d arch -p server  # validate Arch server setup twice
bash docker/test.sh -d arch -p slim --hyprland # desktop bootstrap twice, no compositor
bash docker/run.sh -d fedora            # drop into Fedora container
bash docker/run.sh -d ubuntu            # drop into Ubuntu 24.04 container
```

`docker/test.sh` recreates the selected container and validates commands, login
shell, and Stow links after two setup runs. The Hyprland path also checks local
entrypoint preservation and the autostart marker. It does not test GPU support,
a graphical session, or portal functionality. Do not run it on the host as a
substitute for the container.

Run `python3 scripts/test-nvim.py /absolute/path/to/nvim` to validate the shared
profile through Stow in disposable homes (requires GNU Stow and Neovim).
It checks subprocess-free basic startup, native/mocked WSL clipboard and UTF-8
handling, safe reloads/buffer closing, local settings validation/merging, and
package removal preserving local files. An optional second argument supplies
the plugin repositories in `lazy-lock.json` (fzf-native already built) to check
real completion, Git indicators, parser configuration, Telescope search
(requires `rg`), tree/directory startup, theme reloads, optional features and
offline startup with plugins installed. An optional third argument supplies a
Mason fixture with the TypeScript/CSS/YAML/Bash servers, ShellCheck, and a local
`azure-schema.json` for real language-server and diagnostic checks without
network access. The tests never install into the real home; real Windows
clipboard and interactive terminal behavior remain manual checks.
An optional fourth argument provides a matching parser/query fixture (use `-`
for the Mason argument to skip LSP fixtures). Tests cover native Markdown hover
with TypeScript fences, injection parsing/conceal-line rendering, real LSP `gh`,
missing/old CLI warnings, and safe startup while a legacy plugin awaits update.
Preview regressions exercise asynchronous TypeScript/Bash/Markdown file reads,
native highlighting, missing-parser syntax fallback, and a real visible
Telescope picker preview window (not only result-list matching).

`scripts/test-nvim-project-tools.py` runs actual Conform/nvim-lint save/open
hooks in disposable homes. Supply Neovim, pinned Lazy/Conform/nvim-lint fixtures, two
Prettier npm fixture prefixes, and ESLint 8/9 fixture prefixes with compatible
`@typescript-eslint/parser` dependencies. It checks real JS/TS/CSS/etc. formatting,
legacy/flat ESLint configs, monorepo version selection, ignores, visible errors,
and no global/cwd/other-repository/LSP fallback. Tests use existing project
dependencies and perform no downloads or real-home changes.

Run the lightweight isolated checks with:

```bash
python3 scripts/test-hyprland-bootstrap.py
python3 scripts/test-tmx.py
python3 scripts/test-server.py
python3 scripts/test-worktrees.py
bash -n setup.sh scripts/configure-hyprland.sh docker/test.sh
zsh -n packages/zprofile/.zprofile
make themes-check
```

The Python checks use disposable homes and mocked commands in the system
temporary directory; they do not execute host setup, Stow, or service-manager
operations. The `tmx` checks require Bash, Zsh and tmux and use real private tmux
sockets with attach/switch commands mocked; they never access host sessions.
They cover listing, exact-name attachment, directory handling, 80/20 and 50/50
hooks, program startup, hook isolation/failures, and terminal-size fallbacks.
The server checks require Bash, Git, Make, Stow, and tmux; they cover actual
shell startup, private overrides, read-oriented Git aliases, Stow preservation,
and the server tmux config's new-window/split directory behavior in disposable homes.
The worktree checks use real Git with local remotes in disposable homes, mocked
picker interactions, and a real fzf filter-mode check; they never access host
repositories or the network.
Python's `tempfile` manages creation and cleanup, with no dependency on an
agent-specific directory.

`scripts/test-mise.py` checks real mise activation, first-command Node/npm/npx
and Neovim selection, machine-local Node overrides, project Node version files,
inherited subprocess PATHs, PATH deduplication, declarative bootstrap behavior,
and Stow conflicts/removal
in disposable homes. Pass the mise executable, the unpacked Node LTS fixture and
another Node installation root, and a disposable fixture's
`installs/aqua-neovim-neovim` directory produced by a real Aqua install.
It copies the Neovim fixture and registers the supplied Node builds locally;
it performs no downloads or host installation. This does not validate the
proxy configuration, target-machine performance, or the full container bootstrap.

`docker/run.sh -d <distro> -t <server|slim|full>` runs setup and opens a shell.
For an already-running test container:

```bash
docker compose -f docker/compose.yml exec dotfiles-arch bash
```

Use `docker compose -f docker/compose.yml down` to remove the test containers.
Primary general test target is **Fedora 42+**; desktop bootstrap targets Arch.
See `docs/setup_wsl.md` for WSL2-specific notes.
