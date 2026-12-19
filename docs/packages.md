# Installed Packages (Arch Linux)

Why each deliberately installed package is on the workstation. This is the single
place to look: `docs/setup_hyprland.md` links here instead of keeping its own
package list.

Only explicitly installed packages are listed (`pacman -Qe`); dependencies are not.
Packages kept private are recorded outside the repository in
`~/.secrets/packages`, one `name=reason` per line. Browse with `pkgs`, and see recent
explicit installs with `pkgs --recent`. After a successful `sudo pacman -S` or
`-U`, the shell lists any explicit package without a reason (`pkgs --undocumented`
does the same on demand). See `pkgs --help`; all of it is in
`packages/zshrc/.config/zsh/pacman.zsh`.

## Desktop (Hyprland)

`setup.sh --hyprland` installs this group. Keep it in step with the `pacman`
call in `setup.sh`.

| Package | Why |
|---|---|
| `hyprland` | Wayland compositor |
| `hypridle` | Turns displays off and suspends the system after inactivity |
| `xdg-desktop-portal-hyprland` | Desktop portal backend for Hyprland |
| `foot` | Default terminal emulator for the Hyprland configuration |
| `mako` | Notification daemon |
| `lxqt-policykit` | Polkit authentication agent (`lxqt-policykit-agent`) |
| `waybar` | Top status bar with workspaces, window title, audio, network, tray, and clock |
| `wofi` | Application launcher |
| `swaybg` | Wallpaper renderer |
| `grim` | Cropped screenshots saved to disk and copied to the clipboard (with `slurp`, `wl-clipboard`) |
| `slurp` | Region selection for screenshots |
| `wl-clipboard` | Clipboard access for screenshots and `cliphist` |
| `cliphist` | Session-only clipboard history for text and images |
| `nautilus` | File manager (SUPER + SHIFT + F) |
| `sushi` | Press Space in Nautilus to preview a file |
| `wtype` | Types personal snippets into the focused window (`snippet-type`) |
| `playerctl` | Media-key controls and the `playerctld` daemon for most-recently-active player selection (installed as a dependency on this machine, but `setup.sh` installs it) |
| `libnotify` | `notify-send`, used for the monitor-screenshot and snippet-error notifications (installed as a dependency on this machine, but `setup.sh` installs it) |
| `xdg-desktop-portal-gtk` | Portal backend for GTK apps such as Steam; also required by `gtk4`, so likely a dependency |
| `lxsession` | Unknown: installed with the first setup, nothing depends on it. Candidate for removal |

## Base system and boot

| Package | Why |
|---|---|
| `base` | Arch base system |
| `linux` | Main kernel |
| `linux-headers` | Headers for building kernel modules (NVIDIA) against the main kernel |
| `linux-lts` | Fallback kernel if a mainline update breaks boot |
| `linux-lts-headers` | Headers for building kernel modules (NVIDIA) against the LTS kernel |
| `linux-firmware` | Hardware firmware |
| `amd-ucode` | CPU microcode updates for AMD |
| `grub` | Bootloader |
| `efibootmgr` | Lets GRUB manage UEFI boot entries |
| `sudo` | Run root commands from the normal user |
| `openssh` | SSH client for GitHub and other machines (`sshd` is not enabled) |
| `zram-generator` | Compressed in-RAM swap (8 GiB zram, zstd; `/etc/systemd/zram-generator.conf`) |
| `pacman-contrib` | `checkupdates`, to see pending updates without touching the system database |
| `fakeroot` | Required by `checkupdates` |
| `less` | Pager for git and man pages |
| `which` | Real `/usr/bin/which`; zsh's builtin is not visible to bash scripts, e.g. curl-pipe installers |
| `unzip` | Extracts `.zip` archives |
| `man-db` | Read man pages |
| `man-pages` | Linux man pages for `man-db` |

## Graphics drivers

| Package | Why |
|---|---|
| `nvidia-open` | NVIDIA kernel modules for `linux`; replaced `nvidia-open-dkms` so the modules ship prebuilt instead of building through DKMS |
| `nvidia-open-lts` | NVIDIA kernel modules for `linux-lts`; replaced `nvidia-open-dkms` |
| `nvidia-utils` | NVIDIA userspace driver |
| `lib32-nvidia-utils` | 32-bit NVIDIA libraries, needed by Steam |

## Btrfs and snapshots

| Package | Why |
|---|---|
| `btrfs-progs` | Btrfs filesystem tools |
| `btrfs-assistant` | GUI for managing Btrfs and Snapper snapshots |
| `snapper` | Creates and manages Btrfs snapshots |
| `snap-pac` | Snapshots before and after each `pacman` transaction |

## Network and Bluetooth

| Package | Why |
|---|---|
| `networkmanager` | Network connections (Wi-Fi and Ethernet) |
| `iw` | Wi-Fi diagnostics: power-save state, link and station stats, and `iw event` for scan logging. Used to trace the PoE2 latency spikes to NetworkManager's background scan |
| `bluez` | Bluetooth stack |
| `bluez-utils` | Bluetooth command-line tools such as `bluetoothctl` |
| `blueman` | Bluetooth GUI |

## Audio

| Package | Why |
|---|---|
| `pipewire` | Audio and video server |
| `pipewire-alsa` | Routes ALSA apps through PipeWire |
| `pipewire-pulse` | PulseAudio compatibility for apps that expect PulseAudio |
| `wireplumber` | PipeWire session manager |
| `decibels` | Default audio player; what Nautilus opens for audio files |

## Shell and development tools

| Package | Why |
|---|---|
| `zsh` | Login shell |
| `git` | Version control |
| `github-cli` | `gh`, for PRs and repo work from the terminal |
| `tmux` | Terminal multiplexer |
| `vim` | Fallback editor where `nvim` (from mise) isn't on the PATH, e.g. as root |
| `stow` | Symlinks the packages in this repo into `$HOME` |
| `htop` | Process viewer |
| `jq` | JSON on the command line |
| `inxi` | System and hardware info |
| `ddcutil` | Monitor brightness over DDC/CI (`br` helpers in the zsh package) |
| `python-pip` | Python package installer |
| `python-pipx` | Isolated Python CLI tools |
| `gcc` | C compiler; needed to build Neovim tree-sitter parsers and other native code (`setup.sh`) |
| `make` | Runs the repo's `Makefile` stow targets and builds native code (`setup.sh`, including servers) |
| `docker` | Containers, for the dotfiles test harness and other projects |
| `docker-buildx` | Docker build plugin |
| `docker-compose` | Docker Compose, for multi-container setups such as the test harness |

## Fonts

| Package | Why |
|---|---|
| `noto-fonts` | System sans and monospace fallback; required by `firefox` and `steam` |
| `noto-fonts-emoji` | Color emoji |
| `ttf-jetbrains-mono-nerd` | Font for `foot`, `waybar` and `mako`; monospace with icon glyphs |

## Applications

| Package | Why |
|---|---|
| `firefox` | Default browser |
| `chromium` | Browser for Playwright MCP and browser automation (`/usr/bin/chromium` in the opencode config) |
| `bitwarden` | Password manager |
| `obsidian` | Notes (the vault) |
| `steam` | Games |
| `spotify-launcher` | Spotify |
| `songrec` | Identify songs, like Shazam |
| `spek` | Audio spectrum analyzer |
| `ffmpeg` | Audio and video conversion on the command line. Also a dependency of `firefox` and others, but installed explicitly (`setup.sh`, not on servers) |
| `imagemagick` | `magick`, for image conversion, resizing, and scripting (`setup.sh`, not on servers) |
| `ffmpeg4.4` | Spotify local file playback, per the [Arch Wiki](https://wiki.archlinux.org/title/Spotify); verified: playback stops working without it |
| `rpi-imager` | Flash Raspberry Pi SD cards |

## Miscellaneous

| Package | Why |
|---|---|
| `cowsay` | `cowthink` for the Neovim dashboard quote header |
| `fortune-mod` | `fortune -s` quotes for the Neovim dashboard header |

## Not installed by pacman

Tools installed through mise (Neovim, Node, Bat, Tealdeer, Lazygit, fastfetch,
ripgrep, fd, fzf) are managed in `packages/mise/.config/mise/`, and Oh My Zsh
under `~/.oh-my-zsh`. They do not appear in `pacman -Qe`.

## GTK theme build

`sassc` is needed only to build the external GTK theme; see
[Hyprland setup](setup_hyprland.md#install-the-gtk-theme).
