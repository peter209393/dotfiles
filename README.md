# dotfiles

[简体中文](readme.zh-CN.md) | **English**

Personal dotfiles for **Fish**, **Neovim**, **Ghostty**, **Alacritty**, **i3 / Sway / Hyprland / Waybar / Noctalia**, plus helper scripts for **Obsidian sync** and a **floating agent window**.

Works on **macOS** and **Linux** (Arch / Debian / Ubuntu / Fedora). One command sets up a blank machine.

> For details on each config, see [FEATURES.md](FEATURES.md). For the Neovim config, see [nvim/readme.md](nvim/readme.md).

---

## Quick Start

> Agent-friendly: clone the repo and run `./install.sh`.

```bash
git clone <your-repo-url> ~/works/dotfiles
cd ~/works/dotfiles
./install.sh           # interactive
./install.sh --all     # fully automatic, no prompts
```

The script does:

1. **System packages** — Homebrew on macOS; the distro package manager on Linux.
2. **Oh My Tmux!** — clones upstream into `~/.tmux` and symlinks `~/.tmux.conf`.
3. **Stow symlinks** — links `fish/ nvim/ alacritty/ ghostty/ fcitx5/ i3/ sway/ waybar/ hypr/` into `~/.config/`, `noctalia/` into `~/.local/state/noctalia`, and `tmux/` (`~/.tmux.conf.local`) into `~`.
4. **Fish plugins** — Fisher plus 4 plugins (written to `fish_plugins`; some plugin files are vendored in this repo).
5. **Neovim plugins** — lazy.nvim fetches them on first start.
6. **Env file** — `conf.d/_99_dotfiles_env.fish` (proxy / fcitx).
7. **Linux extras** — sets Thunar as the default file manager; optional Vicinae launcher; deploys `ly/config.ini` to `/etc/ly/config.ini` (sudo symlink) and enables `ly@tty2.service` (display manager on tty2).

### Options

| Option | What it does |
|---|---|
| `./install.sh` | Interactive install (default) |
| `./install.sh --all` | Fully automatic, skip all prompts |
| `./install.sh --stow-only` | Only symlink dotfiles, skip system packages |
| `./install.sh --no-stow` | Only install system packages, skip symlinking |
| `./install.sh -h` | Show help |

---

## Repository Layout

```
dotfiles/
├── install.sh                # One-shot installer (entry point)
├── README.md                 # This file (default, English)
├── readme.zh-CN.md           # Chinese readme
├── FEATURES.md               # Feature-by-feature guide for every config
├── alacritty/                # alacritty.toml + themes/ (colour schemes)
├── ghostty/                  # config
├── fish/                     # Fish shell config
│   ├── config.fish
│   ├── fish_variables
│   ├── completions/          # completions for bun / copilot / fisher / fzf, etc.
│   ├── conf.d/               # modular configs (numbered: OS detect, PATH, toolchains, fzf, key bindings…)
│   └── functions/            # custom functions + vendored plugins (git aliases, bass, fzf wrappers, etc.)
├── nvim/                     # Neovim config (lazy.nvim)
│   ├── init.lua
│   ├── lazy-lock.json        # plugin version lock
│   └── lua/{config,plugins}/
├── fcitx5/                   # fcitx5 input method (config, profile, conf/*.conf)
├── i3/                       # i3 window manager config
├── sway/                     # Sway window manager config
├── waybar/                   # Waybar status bar (config + style.css)
├── hypr/                     # Hyprland config (hyprland.lua, 1.5x HiDPI scaling)
├── ly/                       # ly display manager config (install.sh deploys it to /etc/ly/config.ini; greeter on tty2)
├── noctalia/                 # Noctalia shell settings.toml (stowed to ~/.local/state/noctalia, not ~/.config)
├── tmux/                     # .tmux.conf.local (stowed to ~; pairs with Oh My Tmux!)
├── scripts/                  # standalone scripts
│   ├── agent-float-toggle.sh   # sway/Hyprland Alt+G floating agent chat window (Linux only)
│   ├── obsidian-gdrive-sync.sh # Obsidian vault <-> Google Drive two-way sync (rclone bisync)
│   ├── bluetooth-menu.sh       # Waybar Bluetooth click menu (connect/scan/power)
│   ├── wallpaper-cycle.sh      # sway Alt+Ctrl+W wallpaper switcher
│   ├── waybar-mono-tray.sh     # waybar launcher wrapper with monochrome tray proxy
│   ├── sni-mono-proxy.py       # SNI tray icon monochrome recoloring proxy
│   └── win-stack.py            # Hyprland window stack/group toggle
└── systemd/user/             # systemd user units
    └── obsidian-sync.{service,timer}  # runs the sync script on a schedule
```

---

## What Gets Installed

### macOS (Homebrew)

**Brew formulae:** `stow fish neovim fzf eza fd bat zoxide thefuck lazygit ripgrep jq gh git asdf rustup-init btop`

**Brew casks:** `alacritty ghostty raycast visual-studio-code iterm2 font-fira-code-nerd-font`

**Fish plugins (via Fisher):** `jorgebucaran/fisher`, `PatrickF1/fzf.fish`, `jorgebucaran/fish-git-prompt`, `jethrokuan/z`, `edc/bass`

**Neovim plugins (via lazy.nvim):** every plugin pinned in [`nvim/lazy-lock.json`](nvim/lazy-lock.json) (blink.cmp, fff, catppuccin, nvim-treesitter, conform.nvim, mason.nvim, LSP servers, octo.nvim, and more).

### Linux (Arch / Debian / Fedora)

**Packages:** almost the same CLI list as macOS, minus `asdf rustup-init`; Arch also installs `alacritty ghostty hyprland noctalia dunst wl-clipboard xclip hyprpolkitagent brightnessctl xdg-desktop-portal-hyprland grim slurp ly ttf-firacode-nerd thunar thunar-archive-plugin thunar-volman` (Debian/Fedora only install the core CLI tools, plus `alacritty` on Debian). Rust comes from the `rustup` script; on Debian, `fd` is symlinked from `fdfind` and `eza` is downloaded from GitHub releases. [`install.sh`](install.sh) is the source of truth.

> **Companion packages on a minimal Linux install:** `install.sh` does not yet install `tmux` (for Oh My Tmux!), `fcitx5` (`fcitx5-chinese-addons`, `fcitx5-gtk`, `fcitx5-qt` for Chinese input), or C build/archive tools (`gcc`, `make`, `unzip` — needed as Rust's `cc` linker, by `nvim-treesitter`, and by `mason.nvim`). Install them if they are not already present.

---

## Manual Install (Step by Step)

For fine control or debugging, run the steps in order.

### 1. System packages

**macOS:**

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
brew install stow fish neovim fzf eza fd bat zoxide thefuck lazygit ripgrep jq gh git asdf rustup-init btop
brew install --cask alacritty ghostty raycast visual-studio-code iterm2 font-fira-code-nerd-font
```

**Arch Linux:**

```bash
sudo pacman -S --needed stow fish neovim fzf eza fd bat zoxide thefuck lazygit ripgrep jq github-cli git btop alacritty ghostty hyprland noctalia dunst wl-clipboard xclip hyprpolkitagent brightnessctl xdg-desktop-portal-hyprland grim slurp ly ttf-firacode-nerd thunar thunar-archive-plugin thunar-volman
# Companion packages for tmux, Chinese input (fcitx5), Rust linker, and Neovim treesitter/Mason:
sudo pacman -S --needed tmux fcitx5 fcitx5-chinese-addons fcitx5-gtk fcitx5-qt gcc make unzip
# Pass --no-modify-path so rustup does not write ~/.config/fish/conf.d/rustup.fish (this repo already provides it)
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
```

**Debian / Ubuntu:**

```bash
sudo apt update
sudo apt install -y stow neovim fzf fd-find bat zoxide ripgrep jq gh git btop alacritty tmux build-essential unzip
sudo add-apt-repository -y ppa:fish-shell/release-3 && sudo apt update && sudo apt install -y fish
# fd and bat are named fdfind / batcat in the Ubuntu/Debian repos
sudo ln -sf "$(command -v fdfind)" /usr/local/bin/fd
sudo ln -sf "$(command -v batcat)" /usr/local/bin/bat
# eza: download from a GitHub release
curl -sL "https://github.com/eza-community/eza/releases/latest/download/eza-$(uname -m)-unknown-linux-gnu.tar.gz" \
  | sudo tar -xz -C /usr/local/bin eza
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
```

**Fedora:** `sudo dnf install -y stow fish neovim fzf eza fd bat zoxide ripgrep jq gh git btop tmux gcc make unzip`; install Rust as above (`--no-modify-path`).

### 2. Oh My Tmux!

```bash
git clone --depth 1 https://github.com/gpakosz/.tmux.git ~/.tmux
ln -sf .tmux/.tmux.conf ~/.tmux.conf
```

### 3. Symlink the dotfiles

```bash
cd ~/works/dotfiles
mkdir -p ~/.config
# fish_variables is rewritten atomically by fish (set -U), so exclude it from stow
mkdir -p ~/.config/fish
stow --restow --target="$HOME/.config/fish" --ignore='^fish_variables$' fish

for pkg in nvim alacritty ghostty fcitx5 i3 sway waybar hypr; do
    mkdir -p "$HOME/.config/$pkg"
    stow --restow --target="$HOME/.config/$pkg" "$pkg"
done

# Exception: noctalia's settings.toml lives in the state dir, not ~/.config
mkdir -p ~/.local/state/noctalia
stow --restow --target="$HOME/.local/state/noctalia" noctalia

# Exception: tmux's .tmux.conf.local lives directly in ~
stow --restow --target="$HOME" tmux
```

On Linux with `ly` installed, deploy `ly/config.ini` separately (it lives in `/etc/ly` and requires `sudo`; see [Display manager: ly](#display-manager-ly-linux-only)).

### 4. Fish plugins

This repository **already vendors** Fisher and the 4 plugins under `fish/functions/` and `fish/conf.d/`, so they are active immediately after Step 3 (`stow`). You only need to write `fish_plugins` (for reference) and skip `fisher update` — running `fisher update` on a vendored tree fails with `conflicting files` because Fisher 4 refuses to overwrite existing files:

```bash
# Write the plugin list
cat > ~/.config/fish/fish_plugins <<'EOF'
PatrickF1/fzf.fish
jorgebucaran/fish-git-prompt
jethrokuan/z
edc/bass
EOF

# Only run fisher update on a non-vendored setup:
if [ ! -f ~/.config/fish/functions/__z.fish ]; then
    fish -c "curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher update"
fi
```

### 5. Neovim plugins

Open `nvim` once; `lazy.nvim` detects everything under `lua/plugins/` and installs it.
To sync manually:

```bash
nvim --headless "+Lazy! sync" +qa
```

### 6. Proxy / input-method env vars (optional)

`fish/conf.d/_99_dotfiles_env.fish` is tracked in the repo (and rewritten by `install.sh`) with proxy variables commented out and Linux `fcitx` input-method variables enabled automatically.
Uncomment the proxy lines as needed:

```fish
set -gx http_proxy http://127.0.0.1:7897
set -gx https_proxy http://127.0.0.1:7897
set -gx all_proxy socks5://127.0.0.1:7897
```

---

## Extras

### Obsidian <-> Google Drive sync (Linux only)

Prerequisite: an rclone remote named `gdrive`. The repo must live at `~/dotfiles` (the systemd unit uses an absolute path).

```bash
mkdir -p ~/.config/systemd/user
ln -s ~/dotfiles/systemd/user/obsidian-sync.service ~/.config/systemd/user/
ln -s ~/dotfiles/systemd/user/obsidian-sync.timer   ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now obsidian-sync.timer
```

Logs go to `~/.local/state/obsidian-sync.log`. Before a big vault reorganization, stop the timer first; see the header comments in `scripts/obsidian-gdrive-sync.sh` for the correct order.

### Floating agent window (Linux / sway & Hyprland)

`sway/config` binds `Alt+G` to `scripts/agent-float-toggle.sh`: it starts `pi` if not running, and shows/hides it in a scratchpad otherwise. `hypr/hyprland.lua` binds the same key via a `special:agent` workspace.

> **Path note:** Several Linux configs (`sway/config`, `hypr/hyprland.lua`, `scripts/waybar-mono-tray.sh`, and `noctalia/settings.toml`) currently hardcode `/home/peter/dotfiles/scripts/...` and `/home/peter/hyprland_wallpapers` rather than `$HOME/works/dotfiles`. Update those paths if your username or clone location differs.

### Display manager: ly (Linux only)

`install.sh` symlinks `ly/config.ini` -> `/etc/ly/config.ini` (the stock file is
kept as `config.ini.orig`), disables any conflicting display manager (such as
`lightdm` / `gdm` / `sddm` via `display-manager.service`) and `getty@tty2.service`,
and enables `ly@tty2.service`. Pick **Hyprland** once at the greeter (arrow keys;
`save = true` remembers it). Bare tty1 logins still auto-start sway from the tail
of `fish/config.fish`; a ly session sets `XDG_SESSION_DESKTOP`, so the fallback
is skipped there.

### Wallpapers (Linux / Noctalia)

`noctalia/settings.toml` reads wallpapers from `~/hyprland_wallpapers` and picks a random one at each start. Clone the collection there:

```bash
git clone --depth=1 https://github.com/Ajaymanikandan0x/hyprland_wallpapers.git ~/hyprland_wallpapers
```

### Secrets (not tracked)

`fish/conf.d/local.fish` is gitignored: real private keys and API tokens stay on
the machine only. On a new machine, copy `local.fish.example` to `local.fish`
and fill in real values; the sway voice-type tokens are exported from here too
(environment variables).

---

## Platform Differences

| Component | macOS | Linux |
|---|---|---|
| Package manager | Homebrew | pacman / apt / dnf |
| Window management | Raycast | i3 / Sway / Hyprland |
| Status bar | macOS menu bar | Waybar / Noctalia |
| Terminal | Alacritty / Ghostty | Alacritty / Ghostty |
| Fish path | `/opt/homebrew/bin/fish` (arm64) | `/usr/bin/fish` |
| Rust | `rustup-init` (brew) | `rustup` (script) |
| Extra scripts | — | agent float window, Obsidian sync |

`config.fish` branches on `uname -s`, so one config serves both platforms.

---

## Verify the Install

```bash
# Check versions
fish --version
nvim --version | head -1
alacritty --version
ghostty +version
stow --version
tmux -V
rustc --version

# Key commands should exist
command -v fzf eza fd bat zoxide lazygit gh

# Restart fish
exec fish

# Neovim plugin status (interactive; or use --headless "+Lazy! check" +qa)
nvim +":Lazy"

# LSP servers (interactive)
nvim +":Mason"
```

---

## Uninstall

```bash
cd ~/works/dotfiles
for pkg in fish nvim alacritty ghostty fcitx5 i3 sway waybar hypr; do
    stow --delete --target="$HOME/.config/$pkg" "$pkg"
done
stow --delete --target="$HOME/.local/state/noctalia" noctalia
stow --delete --target="$HOME" tmux
rm -rf ~/.tmux ~/.tmux.conf

# ly display manager (Linux)
sudo systemctl disable ly@tty2.service
sudo rm -f /etc/ly/config.ini
[ -f /etc/ly/config.ini.orig ] && sudo mv /etc/ly/config.ini.orig /etc/ly/config.ini

# Obsidian sync (Linux)
systemctl --user disable --now obsidian-sync.timer
rm -f ~/.config/systemd/user/obsidian-sync.{service,timer}
```

Remove system packages with the matching manager: `brew uninstall <pkg>` / `sudo pacman -Rns <pkg>` / `sudo apt remove <pkg>`.

---

## Troubleshooting

- **stow fails with `existing target is not a symlink`** — a file with the same name exists in the target dir. Run `stow --delete` first, or back it up and remove it. On a fresh Linux machine, `rustup` writes `~/.config/fish/conf.d/rustup.fish` unless `--no-modify-path` is passed — remove that file before running `stow` (this repo already provides `fish/conf.d/rustup.fish`).
- **fisher not found / `conflicting files`** — Fisher 4 and the plugins are vendored under `fish/functions/` and `fish/conf.d/`, so they work immediately after `stow` without running `fisher update`.
- **Neovim plugins fail to install** — check `git`, `gcc`/`make`/`unzip`, the network, and the proxy; retry synchronously with `nvim --headless "+Lazy! clean" "+Lazy! install" +qa`.
- **Alacritty shows squares for glyphs** — make sure FiraCode Nerd Font is installed (`font-fira-code-nerd-font` on macOS, `ttf-firacode-nerd` on Arch Linux).
- **Obsidian sync fails** — check `~/.local/state/obsidian-sync.log`; if the token expired, run `rclone config reconnect gdrive:`; if the baseline is broken, run `obsidian-gdrive-sync.sh --resync`.
- **`df -h` hangs / Google Drive mount stalls** — Tailscale MagicDNS (`100.100.100.100`) intermittently fails DNS; the rclone gdrive mount then blocks its FUSE queue and `df` waits on statfs. Root fix: `sudo tailscale set --accept-dns=false` (back to system default DNS; MagicDNS names stop resolving), or set stable global nameservers (1.1.1.1 / 8.8.8.8) in the tailnet admin console. Quick unlock: `systemctl --user restart gdrive-mount.service`; `df -h -x fuse.rclone` never touches the mount.
