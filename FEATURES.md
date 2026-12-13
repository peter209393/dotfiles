# Dotfiles - Complete Feature Guide

A cross-platform (**macOS** + **Linux**) dotfiles repo for **Fish**, **Neovim**,
**Helix**, **Alacritty**, **Ghostty**, **i3 / Sway / Hyprland / Waybar**, **ly**, and **tmux**. Entry point is `install.sh`.

> See `readme.md` for install steps. This file documents **what each config does
> and how to use every feature**.

---

## Table of Contents

- [0. Install (`install.sh`)](#0-install-installsh)
- [1. Fish Shell](#1-fish-shell)
  - [1a. `config.fish` - the core](#1a-configfish---the-core)
  - [1b. `conf.d/` - modular configs](#1b-confd---modular-auto-sourced-configs)
  - [1c. Fish key bindings](#1c-fish-key-bindings)
  - [1d. Custom Fish functions](#1d-custom-fish-functions)
- [2. Neovim (lazy.nvim)](#2-neovim-lazynvim)
- [3. Alacritty](#3-alacritty)
- [4. Ghostty](#4-ghostty)
- [5. i3 (Linux X11)](#5-i3-linux-x11)
- [6. Sway (Linux Wayland)](#6-sway-linux-wayland)
- [6a. Hyprland + ly (Linux Wayland)](#6a-hyprland--ly-linux-wayland)
- [7. Waybar](#7-waybar)
- [8. Tmux (Oh My Tmux!)](#8-tmux-oh-my-tmux)
- [9. Helix](#9-helix)
- [10. fcitx5 (input method)](#10-fcitx5-input-method)
- [11. Platform cheat-sheet](#11-platform-cheat-sheet)
- [12. Daily-use quick start](#12-daily-use-quick-start)
- [13. Extending the config](#13-extending-the-config)

---

## 0. Install (`install.sh`)

| Command | What it does |
|---|---|
| `./install.sh` | Interactive full install (asks before each step) |
| `./install.sh --all` | Full auto, no prompts |
| `./install.sh --stow-only` | Only symlink the dotfiles into `~/.config`, skip system packages |
| `./install.sh --no-stow` | Only install system packages, skip symlinking |
| `./install.sh -h` | Help |

It is **idempotent** - safe to re-run. The flow:

1. Detect OS (macOS / Linux distro)
2. Install system packages (Homebrew on macOS; pacman / apt / dnf on Linux)
3. Clone Oh My Tmux! to `~/.tmux` and symlink `~/.tmux.conf`
4. `stow` each config dir into place
5. Install Fisher plugins
6. `nvim --headless "+Lazy! sync"` to pull nvim plugins
7. Write `~/.config/fish/conf.d/_99_dotfiles_env.fish` (proxy + fcitx env, commented out)
8. Linux only: deploy `ly/config.ini` to `/etc/ly/config.ini` (sudo symlink) and
   enable `ly@tty2.service`

**Stow targets** (symlinks created):

```
fish/      -> ~/.config/fish
nvim/      -> ~/.config/nvim
helix/     -> ~/.config/helix
alacritty/ -> ~/.config/alacritty
ghostty/   -> ~/.config/ghostty
fcitx5/    -> ~/.config/fcitx5   (conf/cached_layouts stays local)
i3/        -> ~/.config/i3
sway/      -> ~/.config/sway
waybar/    -> ~/.config/waybar
hypr/      -> ~/.config/hypr
noctalia/  -> ~/.local/state/noctalia
tmux/      -> ~   (.tmux.conf.local)
```

`ly/` is **not** stowed - its target `/etc/ly` is root-owned. `install.sh`
instead symlinks `ly/config.ini` -> `/etc/ly/config.ini` with `sudo` (stock file
kept as `config.ini.orig`; package upgrades surface as `.pacnew`).

**Verify after install:**

```bash
fish --version; nvim --version | head -1; hx --version; alacritty --version; ghostty +version
command -v fzf eza fd bat zoxide lazygit gh
exec fish                       # reload shell
nvim +":Lazy" +qa               # plugin status
nvim +":Mason" +qa              # LSP server status
```

---

## 1. Fish Shell

### 1a. `config.fish` - the core

**Login shell** (`status is-login`) sets PATH: `~/.local/bin`, `~/bin`,
`~/.cargo/bin`, plus platform-specific paths (Homebrew arm64/intel, Flutter,
Java 17, Android SDK on macOS; Linuxbrew, snap, flatpak on Linux).

**Interactive shell** (`status is-interactive`):

- **Abbreviations:** `g` -> `git`, `gst` -> `git status -sb`, `ck` -> `cd -`,
  and `?` -> `_crush_query` (macOS only - asks the Crush AI a question).
- **Aliases:** `vim`/`vi` -> `nvim`; `cat` -> `bat`; `ls`/`ll`/`la`/`tree` ->
  `eza` variants; `fd` -> `fdfind` fallback on Ubuntu.
- **Tools:** `thefuck` (alias `f`), `zoxide` (smart `cd` via `z`), `rt` (reload config).
- **Lazy fzf:** fzf keybindings load on first prompt (faster startup).
- **PATH extras:** `bun`, `pnpm`, Antigravity CLI, Qwen Code.

### 1b. `conf.d/` - modular auto-sourced configs

Every `*.fish` file in `conf.d/` is sourced at shell startup.

| File | Purpose |
|---|---|
| `00_os_detect.fish` | Sets `_is_macos` / `_is_linux` flags |
| `10_path_common.fish` | Common PATH for both platforms |
| `11_path_macos.fish` | macOS: Homebrew, Flutter, Java 17, Android SDK |
| `12_path_linux.fish` | Linux: Linuxbrew, snap, flatpak |
| *(tail of `config.fish`)* | **Auto-starts Sway on a bare tty1 login** (Linux) - skipped when a display manager already set `XDG_SESSION_DESKTOP` |
| `30_herd_macos.fish` | Herd-Lite PHP env (macOS) |
| `31_crush_macos.fish` | Ensures Homebrew bin on PATH so `crush` runs from GUI-launched shells |
| `asdf.fish` | ASDF version manager shims |
| `foundry.fish` | Foundry (Solidity) `~/.foundry/bin` |
| `rustup.fish` | Rust cargo env |
| `z.fish` | `z` directory jumper (jethrokuan/z, vendored); data path + `$HOME` exclusion derived per-session, never stored in `fish_variables` (multi-machine safe); `__z_add`/`__z` guard empty `$Z_DATA` (awk stdin hang) |
| `fzf.fish` | fzf.fish keybindings + uninstall handler |
| `keybinds.fish` | Vim-style key bindings (see 1c) |
| `claude.fish` | Adds `~/.local/bin` to PATH |
| `local.fish` | Machine-local secrets, gitignored. Template: `local.fish.example` (`PRIVATE_KEY`, `BSC_DEPLOY_SECRET_KEY`, AI tokens) |
| `_99_dotfiles_env.fish` | Generated by install.sh - proxy + fcitx env (commented) |
| `fish_frozen_key_bindings.fish` | Fish 4.3 migration shim |

**To enable a proxy**, edit `~/.config/fish/conf.d/_99_dotfiles_env.fish` and
uncomment:

```fish
set -gx http_proxy http://127.0.0.1:7897
set -gx https_proxy http://127.0.0.1:7897
set -gx all_proxy socks5://127.0.0.1:7897
```

### 1c. Fish key bindings

Defined in `conf.d/keybinds.fish`:

| Key | Action |
|---|---|
| `Ctrl+F/B` | forward / backward char |
| `Ctrl+A/E` | line start / end |
| `Alt+F/B` | forward / backward word |
| `Ctrl+P/N` | prev / next history |
| `Ctrl+R` | search history |
| `Ctrl+W` | delete word before cursor |
| `Alt+D` | delete word after cursor |
| `Ctrl+K/U` | kill to end / start of line |
| `Ctrl+L` | clear screen |
| `Ctrl+T` | transpose chars |
| `Alt+T` | transpose words |
| `Ctrl+/` | undo |
| `Alt+R` | redo |
| `Ctrl+D` | delete char (does **not** exit on empty line - safe) |

**fzf.fish bindings** (from `conf.d/fzf.fish`):

| Key | Action |
|---|---|
| `Ctrl+R` | search command history |
| `Ctrl+F` | search directories |
| `Alt+C` | search git status |
| `Alt+L` | search git log |
| `Alt+P` | search processes |
| `Alt+V` | search variables |

### 1d. Custom Fish functions

**Git shortcuts:**

| Func | Action |
|---|---|
| `ga [files]` | `git add` (all if no arg) |
| `gacm "msg"` | add + commit + push |
| `gc "msg"` | commit |
| `gp` / `gl` | push / pull |
| `gco [branch]` | checkout (`-` if no arg) |
| `gcb <name>` | create + checkout branch |
| `gbr` | list all branches |
| `glog` | pretty graph log |
| `gdev` | switch git user to `dev <dev@dev.io>` |
| `gpeter` | switch git user to `Peter3000 <peter3000@duck.com>` |

**File / fuzzy-finder helpers:**

| Func | Action |
|---|---|
| `mkcd <dir>` | mkdir + cd |
| `cdf` | fzf-pick a directory and cd into it |
| `ff` | fzf-pick a file (bat preview) and open in nvim |
| `catf <file>` | view file with bat syntax highlighting |
| `grepf <term>` | grep -rn + fzf + open match in nvim at line |
| `fk` | fzf-pick a process and kill -9 |
| `bak <file>` | copy to `file.bak` |
| `cpr` | copy current path to clipboard (wl-copy / xclip / pbcopy) |
| `untar <archive>` | auto-extract `.tar.gz` / `.bz2` / `.xz` / `.tar` |
| `myip` | show local + public IP |

**Solidity / RPC helper - `fordrunrpc`:** manages named RPC URLs (global list at
`~/.config/fordrun-rpc/urls`) and syncs the current URL into `.env`,
`foundry.toml`, `fordrun.toml`, plus a universal `FORDRUN_RPC_URL` var.

```
fordrunrpc ls                 # list saved RPCs (* = current)
fordrunrpc use <name|url>     # switch + sync config files
fordrunrpc bind <name|url>    # pin current project to an RPC
fordrunrpc unbind             # remove project pin
fordrunrpc add <name> <url>   # add a named RPC
```

**Prompt** (`fish_prompt` + `fish_right_prompt`): left shows
`user@host path ❯❯❯` (red `#` on root); right shows exit status + rich git
status:

| Glyph | Meaning |
|---|---|
| `⬆` / `⬇` | ahead / behind remote |
| `✭` | stashed changes |
| `✚` | added files |
| `✖` | deleted files |
| `✱` | modified files |
| `➜` | renamed files |
| `═` | unmerged files |
| `◼` | untracked files |

**Reload after edits:** `rt` (or `exec fish`).

---

## 2. Neovim (lazy.nvim)

Leader = `Space`, localleader = `\`. Colorscheme: **Catppuccin Mocha**.
Entry: `init.lua` -> `lua/config/lazy.lua`.

### 2a. Options (`lua/config/options.lua`)

- 4-space indent, relative line numbers, cursorline, persistent undo, mouse on,
  smart case search, `signcolumn=yes`, splits open right/below.
- **Clipboard shares with system** (`unnamedplus`).
- **Window/popup transparency** `winblend=20 pumblend=20`.
- Neovide tweaks (cursor animation) when running in Neovide.

### 2b. Global keymaps (`lua/config/keymaps.lua`)

| Key | Action |
|---|---|
| `-` | open Oil file browser (float) |
| `\` | vertical split |
| `<leader>bd` | close buffer |
| `Ctrl+H/J/K/L` | move between windows |
| `Ctrl+I` | LSP signature help |

### 2c. Plugins (35, locked in `lazy-lock.json`)

**Fuzzy finding - fzf-lua** (NOT Telescope):

| Key | Action |
|---|---|
| `<leader>ff` | find files |
| `<leader>fg` | live grep |
| `<leader>fc` | find files in nvim config dir |
| `<leader><leader>` | switch buffers |

**File browser - oil.nvim:** edit dirs like buffers. `-` opens it floating.

**LSP - nvim-lspconfig + mason + fidget.** Auto-installed servers (via
`mason-tool-installer`): `zls bashls marksman phpactor clangd gopls rust_analyzer
ts_ls lua_ls` + `stylua`. On `LspAttach`:

| Key | Action |
|---|---|
| `gd` | goto definition (fzf-lua) |
| `gr` | references |
| `gI` | implementation |
| `gD` | declaration |
| `<leader>D` | type definition |
| `<leader>ds` | document symbols |
| `<leader>ws` | workspace symbols |
| `<leader>cr` | rename |
| `<leader>ca` | code action (normal + visual) |
| `<leader>th` | toggle inlay hints |

Diagnostics: virtual text + signs (`󰅚 󰀪 󰋽 󰌶`), hover-highlight of references,
rounded borders.

**Completion - blink.cmp** (NOT nvim-cmp), `super-tab` preset (Tab to accept).
Sources: `lsp, path, snippets, buffer, emoji, sql`. Emoji completion in
`gitcommit` / `markdown`; SQL completion in `.sql` files. Signature help enabled.

**Git - gitsigns.nvim:**

| Key | Action |
|---|---|
| `]h` / `[h` | next / prev hunk |
| `<leader>hs` | stage hunk |
| `<leader>hr` | reset hunk |
| `<leader>hS` | stage buffer |
| `<leader>hR` | reset buffer |
| `<leader>hu` | undo stage hunk |
| `<leader>hp` | preview hunk |
| `<leader>hb` | blame line (full) |
| `<leader>hd` / `<leader>hD` | diff this / diff `~` |
| `ih` (visual/operator) | select inner hunk |

**GitHub PR review - octo.nvim** (needs `gh` CLI authed). Full workflow in
`nvim/readme.md`. Headline keys:

| Key | Action |
|---|---|
| `<leader>pr` | list PRs |
| `<leader>po` | list + checkout PR |
| `<leader>pi` | list issues |
| `<leader>pf` | list changed files |
| `<leader>pc` | list commits |
| `<leader>pd` | show PR diff |
| `<leader>pa` | approve |
| `<leader>pr` | reject / request changes |
| `<leader>pm` | merge |
| `<leader>psm` | squash + merge |
| `<leader>ca` | add comment |
| `<leader>sa` | add suggestion (in diff / review thread) |
| `]c` / `[c` | next / prev comment |
| `]t` / `[t` | next / prev thread |
| `Ctrl+B` / `Ctrl+Y` | open in browser / copy URL |
| `<leader>rp` | reaction 🎉 |
| `<leader>rh` | reaction ❤️ |
| `<leader>re` | reaction 👀 |
| `<leader>r+` / `r-` | reaction 👍 / 👎 |
| `<leader>rr` | reaction 🚀 |
| `<leader>rl` | reaction 😄 |

**Diagnostics panel - trouble.nvim:**

`<leader>xx` diagnostics - `<leader>xX` buffer diagnostics - `<leader>xL`
loclist - `<leader>xQ` quickfix.

**Other plugins:**

- **conform.nvim** - format on save: Lua -> stylua, Python -> isort + black,
  Rust -> rustfmt, JS/TS -> prettierd / prettier.
- **nvim-treesitter** - parsers: c3, zig, php, rust, vimdoc, js/ts, c, go, lua,
  jsdoc, bash, css, kotlin. `auto_install=false` (manual via `:TSInstall`).
- **ts-comments.nvim** - treesitter-aware comments.
- **which-key.nvim** - press `<leader>?` to see buffer-local keymaps; popup hints
  on `<leader>`.
- **nvim-surround** - `cs` / `ds` / `ys` to change / delete / add surroundings.
- **multicursor.nvim** - multi-cursor editing:
  - `Up/Down` add cursor above/below - `<leader>Up/Down` skip
  - `<leader>n` / `<leader>s` add / skip by word match - `N` / `S` backwards
  - `Ctrl+LeftClick` add cursor - `Ctrl+Q` toggle cursors
  - In multi-cursor layer: `Left/Right` switch main, `<leader>x` delete cursor,
    `Esc` clear
- **nvim-autopairs**, **indent-blankline**, **lsp_signature**, **markdown-preview**,
  **todo-comments** (highlight `TODO/FIXME/HACK`), **go.nvim** (Go dev),
  **lualine** (statusline), **mini.icons**.

**Plugin management:**

- `:Lazy` - UI (install / update / sync / clean)
- `:Lazy sync` / `:Lazy update` / `:Lazy clean`
- `:Mason` - manage LSP servers / formatters / tools
- `:TSUpdate` - update Tree-sitter parsers
- `:ConformInfo` - view formatting status for current buffer

Lua auto-formats with `stylua` on save.

---

## 3. Alacritty

Config in `alacritty/alacritty.toml`:

- **Theme:** not inline any more - `[general] import` pulls one file out of
  `alacritty/themes/`. Switching is a one-line edit; the current pick is
  **Carbonfox** (`#161616`). Shipped: `carbonfox`, `vesper` (`#101010`), `ayu`
  (`#0b0e14`), `flexoki_dark` (`#100f0f`), `kanagawa_dragon` (`#181616`),
  `catppuccin_mocha` (`#1e1e2e`, the old default).
- Those files are **generated from Ghostty's built-in themes**
  (`/usr/share/ghostty/themes/<Name>`), so both terminals render the same
  palette as long as the two configs name the same theme.
- **Font:** FiraCode Nerd Font, size **15**.
- **Window:** 8px base padding with `dynamic_padding` spreading leftover
  pixels, fully opaque (`opacity = 1`), beam cursor (thickness 0.3), 5000
  scrollback lines, selection saves to clipboard.
- **Key bindings:** `Ctrl+Shift+C/V` copy/paste, `Ctrl+Cmd+B` send `\e\b`,
  `Ctrl+Cmd+Q` quit, `Ctrl+=/-/0` font size, `F11` fullscreen, `Ctrl+L` clear.

**Where to browse colour schemes:**

| Source | What it is |
|---|---|
| `ghostty +list-themes` | Local, interactive, 463 themes previewed live. The fastest way to pick. |
| [iterm2colorschemes.com](https://iterm2colorschemes.com/) | Screenshot gallery of the same collection Ghostty bundles. |
| [alacritty/alacritty-theme](https://github.com/alacritty/alacritty-theme) | Ready-made Alacritty TOMLs, drop into `alacritty/themes/`. |
| [terminal.sexy](https://terminal.sexy) | Build or tweak a palette by hand, export to either format. |

To adopt a theme Ghostty has but `themes/` does not, copy the palette out of
`/usr/share/ghostty/themes/<Name>` into a new file in the same shape as the
existing ones (`palette = N=#hex` maps to `colors.normal` 0-7 and
`colors.bright` 8-15), then point the `import` line at it.

---

## 4. Ghostty

Config in `ghostty/config` (symlinked to `~/.config/ghostty/config`).
Validate any change with `ghostty +validate-config`.

- **Font:** FiraCode Nerd Font, size **14**, ligature features `ss01 ss02 cv30`.
- **Theme:** **Carbonfox**, fully opaque (`background-opacity = 1`), bar cursor
  (no blink). Ghostty ships 463 themes - `ghostty +list-themes` is an
  interactive picker with live preview, and it is the list the Alacritty theme
  files are generated from.
- **Window:** 8px balanced padding, macOS tabs titlebar.
- **Keys / clipboard:** Option-as-Alt, copy-on-select to clipboard, paste
  protection off, no close confirmation.
- **Shell:** fish integration (cursor, sudo, title), 2x mouse scroll,
  quit after last window closes.

---

## 5. i3 (Linux X11)

Config in `i3/config`:

- **Mod = Alt.** Vim keys `h j k l` move focus; `Shift+hjkl` move window.
- `Alt+Enter` terminal (alacritty) - `Alt+Shift+Q` kill - `Alt+P` rofi launcher
  (drun).
- `Alt+Ctrl+H` split horizontal - `Alt+Shift+V` split vertical.
- `Alt+F` fullscreen - `Alt+S/W/E` stacking / tabbed / toggle-split -
  `Alt+Shift+Space` float toggle - `Alt+Space` focus tiling<->float.
- Workspaces `Alt+1..0`, move window `Alt+Shift+1..0`.
- `Alt+R` resize mode (hjkl to resize, Esc/Enter to exit).
- `Alt+Shift+C` reload - `Alt+Shift+R` restart - `Alt+Shift+E` exit i3.
- Volume keys via pactl; `i3status` bar at bottom.
- File-chooser dialogs float automatically (centered 800x600).
- **Gaps:** `gaps inner 8` / `gaps outer 4`, `default_border pixel 2` with
  `smart_borders on` (single window on screen = no border).

---

## 6. Sway (Linux Wayland)

Config in `sway/config`:

- **Mod = Alt**, vim keys `h j k l`. Same window-management model as i3 but
  Wayland.
- `Alt+Enter` alacritty - `Alt+Shift+Q` kill - `Alt+Shift+C` reload -
  `Alt+Shift+E` exit.
- `Alt+B/V` split h/v - `Alt+S/W/E` layouts - `Alt+F` fullscreen -
  `Alt+Shift+Space` float.
- **Scratchpad:** `Alt+Shift+-` send to scratchpad - `Alt+-` show.
- `Alt+R` resize mode.
- **Gaps + borders:** `gaps inner 8` / `gaps outer 4`, `default_border pixel 2`
  with `smart_borders on`; `client.*` colors are Catppuccin Mocha (mauve
  `#cba6f7` focused, surface `#313244` unfocused, red `#f38ba8` urgent);
  `Alt+Shift+G` enters a `gaps` mode (`j`/`k` or `-`/`+`
  adjust the focused workspace, `0` resets, `Esc` exits).
- `Alt+P` opens **Vicinae** launcher; `Print` = full screenshot to clipboard;
  `Alt+Shift+S` = region to clipboard; `Alt+Ctrl+S` = region to file.
- **Wallpaper:** `Alt+Ctrl+W` random (same key as Hyprland), `Alt+Ctrl+Shift+W`
  next, via `scripts/wallpaper-cycle.sh` (`next`/`prev`/`random`) cycling
  `~/hyprland_wallpapers` - the same library Hyprland/Noctalia uses. The static
  `output * bg` line in the config wins again at next login.
- **Autostarts:** fcitx5 (input method), voice-type (ZAI), vicinae server, dunst
  (notifications); restarts pipewire / wireplumber / xdg-desktop-portal.
  `blueman-applet` and `nm-applet` are **commented out on purpose** - their tray
  icons are the only colour left on an otherwise monochrome bar, and Waybar
  already covers the network. Bluetooth and NetworkManager themselves are
  untouched: `blueman-manager`, `nm-connection-editor` (click the Waybar WiFi
  glyph) and `nmtui` all still work.
- `Ctrl` remapped to CapsLock (`xkb_options ctrl:nocaps`); adaptive sync and 10-bit
  color off (both caused whole-screen stalls on the Intel eDP panel); `DP-1` scaled 1.5x.
- Bar = **Waybar** (bottom). Android Emulator floats.

> On Linux, **tty1 auto-launches Sway** from the tail of `fish/config.fish`.
> A ly-started session sets `XDG_SESSION_DESKTOP`, so the exec is skipped there.

---

## 6a. Hyprland + ly (Linux Wayland)

Config in `hypr/hyprland.lua` (stowed to `~/.config/hypr/hyprland.lua`; needs a
Lua-enabled Hyprland build - the old `hyprland.conf` is no longer read):

- **Mod = Alt**, same vim-key window model as sway/i3: `Alt+H/J/K/L` focus,
  `Alt+Shift+H/J/K/L` move, `Alt+1..0` workspaces, `Alt+Shift+1..0` move to
  workspace. `Alt+R` resize submap (`H/J/K/L`, `Return`/`Esc` exits).
- `Alt+Enter` alacritty - `Alt+Shift+Q` kill - `Alt+Shift+C` reload -
  `Alt+Shift+E` exit.
- **Shell = Noctalia** (`noctalia -d`): `Alt+P` launcher, `Alt+Shift+B` bar
  toggle, `Alt+,` settings. Lock via `Alt+Ctrl+L`. Wallpaper: random pick from
  `~/hyprland_wallpapers` at each start (clone command in README); `Alt+Ctrl+W`
  picks a new random one now.
- **Window groups** driven by `scripts/win-stack.py`: `Alt+S` stacks every
  tiled window on the workspace into one group, `Alt+E` unstacks; `Alt+W` /
  `Alt+Shift+W` cycle group members.
- **Scratch workspaces:** `special:scratch` (`Alt+-` toggle, `Alt+Shift+-`
  send) and `special:agent` for the floating agent window (`Alt+G`, same
  `scripts/agent-float-toggle.sh` as sway).
- Flat by design: no blur, no shadows, no animations, `rounding = 0`, gaps 10/20,
  2px Catppuccin Mocha borders (mauve active / surface inactive). Monitor at
  `preferred`, **1.5x scale**, `xwayland force_zero_scaling`.
- Input: `ctrl:nocaps`, repeat 225ms/33Hz, natural scroll + tap-to-click.
- Media keys: volume/mute (pulse), brightness 5% steps; screenshots: `Print`
  full -> clipboard, `Alt+Shift+S` region -> clipboard, `Alt+Ctrl+S` region ->
  `~/Pictures/`.
- Autostarts: foot server, noctalia, fcitx5, hyprpolkitagent; restarts pipewire /
  wireplumber / xdg-desktop-portal(-hyprland).
- Android Emulator and `agent-float` windows float automatically.

### ly display manager (login screen)

- `ly/config.ini` holds only overrides (`hide_version_string`, `save = true`);
  everything else stays at ly defaults (`/etc/ly/config.ini.example` documents
  all keys).
- `install.sh` symlinks it to `/etc/ly/config.ini` and enables `ly@tty2.service`:
  the greeter owns **tty2**, bare tty1 logins keep the Sway fallback above.
- Session list comes from `/usr/share/wayland-sessions`; pick **Hyprland** once
  (arrow keys move between login / password / session) - `save = true` remembers
  it. F1 shutdown, F2 reboot, F3 sleep, F7 show password.

---

## 7. Waybar

Config in `waybar/config` + `waybar/style.css`:

**Flat edge-to-edge bar**, 26px, solid `#11111b` (Mocha crust) - no gaps, no
rounded corners. Everything is monochrome; only the focused workspace and alert
states light up.

- left = `sway/mode` (peach block, only visible in `resize` / `gaps` mode) +
  `sway/workspaces` - the focused workspace renders as a bright `●`, the rest
  stay dim numbers
- center = `clock`, `Friday 15:01`; click toggles the full date, hover = calendar
- right = `battery`, `pulseaudio`, `network`, `tray` - **icon only**, the
  percentages and SSID live in the tooltips. Scroll on the volume icon to adjust,
  click to mute.

No window title on the bar. The tray is deliberately near-empty: Bluetooth and
network applets are commented out in `sway/config`, and fcitx5's tray icon is off
via the tracked `fcitx5/config`:

```ini
[Behavior/DisabledAddons]
0=notificationitem
```

fcitx5 options of list type need that section-with-numeric-keys form - a plain
`DisabledAddons=notificationitem` under `[Behavior]` parses but does nothing.

**Tray icons are recoloured monochrome** by `scripts/sni-mono-proxy.py`. Tray
apps (Telegram & co.) send their icon as a raw ARGB pixmap over the
StatusNotifierItem D-Bus protocol - no icon name, so neither the GTK icon theme
nor CSS can touch it. The proxy owns `org.kde.StatusNotifierWatcher` before
Waybar starts (Sway runs `scripts/waybar-mono-tray.sh` as `swaybar_command`,
which launches the proxy then execs waybar), proxies every registered tray item
on its own bus connection, and rewrites only the pixmap: luminance becomes
alpha, RGB becomes the bar's text colour. Menus, clicks and unread-badge icon
updates are forwarded untouched. Needs `python-dbus-next`; if the proxy fails,
Waybar still starts - the tray just stays colourful. One D-Bus connection per
tray item is mandatory: GLib clients resolve the well-known name to its unique
name before sending, so sharing one connection would make `/StatusNotifierItem`
and `/MenuBar` ambiguous across apps.

Icons are Nerd Font glyphs and the file assumes **FiraCode Nerd Font**. They are
written as JSON `\u` escapes (surrogate pairs for the `U+F0xxx` Material range),
not as literal characters - literal PUA glyphs are easy to lose to an editor or a
shell heredoc, and a lost glyph shows up as a silently empty module rather than
an error.

> Reload after editing: `pkill -SIGUSR2 waybar` restarts it, but Sway owns the
> process (`swaybar_command` -> `scripts/waybar-mono-tray.sh`), so
> `swaymsg reload` / `Alt+Shift+C` is the reliable way to bring it back.

---

## 8. Tmux (Oh My Tmux!)

`install.sh` clones `gpakosz/.tmux` to `~/.tmux` and symlinks `~/.tmux.conf` ->
upstream; your local overrides live in `~/.tmux.conf.local` (stowed from
`tmux/.tmux.conf.local`).

Key customizations:

- **Prefix = `Ctrl+Cmd+B`** (stock `Ctrl+A` / `Ctrl+B` freed for apps).
  `tmux_conf_preserve_stock_bindings=false`.
- **Mouse on** (`set -g mouse on`); `prefix + m` toggles mouse.
- New panes retain current path; themed status line with battery, uptime, clock,
  hostname, username, root indicator.
- TPM plugin manager is wired up but **no plugins enabled** by default -
  uncomment `set -g @plugin '...'` lines to add (resurrect, continuum, copycat,
  cpu).
- Custom `#{weather}`, `#{online}`, `#{wan_ip_v4}` shell variables are available
  (commented examples at the bottom of `.tmux.conf.local`).
- Reload config: `prefix + r` (Oh My Tmux default) after editing
  `.tmux.conf.local`.

---

## 9. Helix

Stowed to `~/.config/helix` (`helix/config.toml`). A modal editor that works
out of the box - pairs well with Neovim on remote or minimal machines.

- **Theme:** `base16_transparent` - dark, keeps the terminal background
  (transparent) so the compositor wallpaper shows through. Try others at
  runtime with `:theme <Tab>`; write the winner into `theme =`.
- **Editing:** true color; buffer tabs appear only with multiple files;
  cursor line highlight; **relative line numbers** (`5j` / `3k` jumps).
- **Shell commands:** `:sh` and friends run through a **login fish** shell
  (`shell = ["fish", "-l", "-c"]`), so PATH and env match your interactive
  shell.
- **Cursor shapes:** bar (insert), block (normal), underline (select).
- **Status line:** left = mode, spinner, file name, modification indicator;
  right = git branch, diagnostics, selections, position, encoding, line
  ending. **Indent guides** are on.
- **Custom themes:** drop a `themes/*.toml` from
  [tinted-helix](https://github.com/tinted-theming/tinted-helix) into
  `helix/themes/` (or write one that `inherits` a built-in and overrides a few
  `palette` slots). The file name becomes the theme name (`:theme mytheme`).
  See `helix/themes/README.md`.

Daily keys (Helix default): selections follow the cursor; `v` select, `x`
expand line, `%` whole file, `Space` leader (file picker, grep), `:` command
mode. Docs: https://docs.helix-editor.com/configuration.html

---

## 10. fcitx5 (input method)

Tracked as its own stow package - `fcitx5/config`, `fcitx5/profile` and
`fcitx5/conf/*.conf` link into `~/.config/fcitx5/`. `conf/cached_layouts` is a
generated keyboard-layout cache, left untracked and gitignored.

- **Groups:** `keyboard-us` + `pinyin`. `Ctrl+Space` toggles, `Super+Space`
  cycles groups, `Shift_L` is the alt-trigger.
- **Pinyin:** Ziranma shuangpin profile, 7 candidates per page, `;` for
  quickphrase, `v` as quickphrase prefix, cloud pinyin off. Fuzzy matching is
  conservative - only `ue/ve`, `ng/gn`, inner-segment and partial-final are on;
  the `zh/z`, `an/ang`, `l/n` style pairs are all off.
- **Simplified <-> Traditional:** `Ctrl+Shift+F` (OpenCC).
- **No tray icon** - the `notificationitem` addon is disabled:

```ini
[Behavior/DisabledAddons]
0=notificationitem
```

> fcitx5's list-type options need that section-with-numeric-keys form. A plain
> `DisabledAddons=notificationitem` under `[Behavior]` parses without error and
> does nothing at all.

Verified that fcitx5 rewrites these files in place rather than replacing them, so
the symlinks survive a graceful exit and runtime input-method switches - the
config does not silently drift back out of the repo.

> It does rewrite them, though, so expect `git status` noise after a restart.
> fcitx5 normalises its files by **commenting out every option that sits at its
> default**, which makes the diff look like settings were wiped when nothing
> changed - `# PageSize=7` is still 7. Check a value really moved before acting
> on one of these diffs; most of what is listed above turns out to be fcitx5's
> own defaults rather than deliberate tuning.

---

## 11. Platform cheat-sheet

| Component | macOS | Linux |
|---|---|---|
| Packages | Homebrew | pacman / apt / dnf |
| Launcher | Raycast (cask) | i3 rofi / Sway Vicinae |
| Status bar | macOS menu bar | Waybar |
| Terminal | Alacritty / Ghostty | Alacritty / Ghostty (arch) |
| WM | - | i3 (X11) / Sway (Wayland) |
| Fish path | `/opt/homebrew/bin/fish` (arm64) | `/usr/bin/fish` |
| Rust | `rustup-init` (brew) | rustup script |
| Extras | Herd (PHP), Crush AI, Flutter, Java, Android SDK | fcitx5, dunst, thunar, wl-clipboard |

`config.fish` and the `conf.d/*` files branch on `uname -s` so **one config
serves both OSes**.

---

## 12. Daily-use quick start

```bash
# shell
z <partial>          # jump to a frequent dir (zoxide)
ff                   # fuzzy-find a file, opens in nvim
cdf                  # fuzzy-cd
? how do I ...       # ask Crush (macOS)
gst                  # git status -sb

# git one-liners
gacm "fix: thing"    # add + commit + push
gcb feature-x        # new branch
glog                 # pretty log

# Solidity RPC
fordrunrpc use mainnet
fordrunrpc bind mainnet   # pin this project to mainnet
```

```vim
" nvim - plugins auto-install on first run
<leader>ff          " find file
<leader>fg          " live grep
-                   " oil browser
\                   " vsplit
gd / gr             " lsp go-to definition / references
<leader>ca          " code action
<leader>xx          " diagnostics panel
<leader>po          " review a GitHub PR
```

---

## 13. Extending the config

- **Fish function:** drop `~/.config/fish/functions/foo.fish` (auto-available).
- **Fish config snippet:** drop `~/.config/fish/conf.d/foo.fish` (auto-sourced).
- **nvim plugin:** add `lua/plugins/foo.lua` returning a lazy spec, then
  `:Lazy sync`.
- **nvim LSP server:** add the name to the `servers` table in
  `lua/plugins/lsp.lua` (mason installs it).
- **Waybar module:** add to `waybar/config` JSON + style in `waybar/style.css`.
- **tmux plugin:** uncomment a `set -g @plugin '...'` line in
  `tmux/.tmux.conf.local`, then `prefix + I` to install via TPM.

---

## Security note

`fish/conf.d/local.fish` holds machine-local secrets (`PRIVATE_KEY`,
`BSC_DEPLOY_SECRET_KEY`, AI tokens). It is **gitignored**; `local.fish.example`
is the tracked template. Copy it to `local.fish` on a new machine and fill in
real values.
