# dotfiles

**简体中文** | [English](README.md)

个人 dotfiles 仓库,包含 **Fish**、**Neovim**、**Ghostty**、**Alacritty**、**i3 / Sway / Hyprland / Waybar / Noctalia** 的配置,以及 **Obsidian 同步**、**agent 漂浮窗**等辅助脚本。

支持 **macOS** 和 **Linux**(Arch / Debian / Ubuntu / Fedora)。一条命令即可在空白机器上完成全部安装。

> 各配置的功能细节见 [FEATURES.md](FEATURES.md);Neovim 配置说明见 [nvim/readme.md](nvim/readme.md)。

---

## 快速开始

> 适合任何 Agent 自动化执行:克隆后运行 `./install.sh` 即可。

```bash
git clone <your-repo-url> ~/works/dotfiles
cd ~/works/dotfiles
./install.sh           # 交互式
./install.sh --all     # 全自动,不询问
```

脚本会自动完成:

1. **系统包** — macOS 用 Homebrew,Linux 用发行版自带包管理器
2. **Oh My Tmux!** — 克隆上游到 `~/.tmux`,软链 `~/.tmux.conf`
3. **Stow 软链接** — `fish/ nvim/ alacritty/ ghostty/ fcitx5/ i3/ sway/ waybar/ hypr/` 链接到 `~/.config/`,`noctalia/` 链接到 `~/.local/state/noctalia`,`tmux/`(`~/.tmux.conf.local`)链接到 `~`
4. **Fish 插件** — Fisher + 4 个插件(写进 `fish_plugins`;部分插件文件已 vendored 在仓库内)
5. **Neovim 插件** — lazy.nvim 首次启动自动拉取
6. **环境变量文件** — `conf.d/_99_dotfiles_env.fish`(代理 / fcitx)
7. **Linux 附加** — Thunar 设为默认文件管理器;可选安装 Vicinae 启动器;部署 `ly/config.ini` 到 `/etc/ly/config.ini`(sudo 软链)并启用 `ly@tty2.service`(tty2 登录界面)

### 参数

| 参数 | 说明 |
|---|---|
| `./install.sh` | 交互式安装(默认) |
| `./install.sh --all` | 全自动,跳过所有确认 |
| `./install.sh --stow-only` | 只软链接 dotfiles,不装系统包 |
| `./install.sh --no-stow` | 只装系统包,不链接 dotfiles |
| `./install.sh -h` | 查看帮助 |

---

## 仓库结构

```
dotfiles/
├── install.sh                # 一键安装脚本(本仓库入口)
├── README.md                 # 英文说明(默认)
├── readme.zh-CN.md           # 本文件
├── FEATURES.md               # 各配置的功能细节与用法
├── alacritty/                # alacritty.toml + themes/(配色方案)
├── ghostty/                  # config
├── fish/                     # Fish shell 配置
│   ├── config.fish
│   ├── fish_variables
│   ├── completions/          # bun / copilot / fisher / fzf 等补全
│   ├── conf.d/               # 模块化配置(编号排序:OS 检测、PATH、工具链、fzf、快捷键…)
│   └── functions/            # 自定义函数 + vendored 插件(git 别名、bass、fzf 包装等)
├── nvim/                     # Neovim 配置(lazy.nvim)
│   ├── init.lua
│   ├── lazy-lock.json        # 插件版本锁
│   └── lua/{config,plugins}/
├── fcitx5/                   # fcitx5 输入法(config、profile、conf/*.conf)
├── i3/                       # i3 窗口管理器配置
├── sway/                     # Sway 窗口管理器配置
├── waybar/                   # Waybar 状态栏(config + style.css)
├── hypr/                     # Hyprland 配置(hyprland.lua,1.5x HiDPI 缩放)
├── ly/                       # ly 显示管理器配置(install.sh 部署到 /etc/ly/config.ini;登录界面在 tty2)
├── noctalia/                 # Noctalia shell settings.toml(stow 到 ~/.local/state/noctalia,不是 ~/.config)
├── tmux/                     # .tmux.conf.local(stow 到 ~,配合 Oh My Tmux! 使用)
├── scripts/                  # 独立脚本
│   ├── agent-float-toggle.sh   # sway / Hyprland Alt+G 漂浮 agent 聊天窗(仅 Linux)
│   ├── obsidian-gdrive-sync.sh # Obsidian vault ↔ Google Drive 双向同步(rclone bisync)
│   ├── bluetooth-menu.sh       # Waybar 蓝牙点击菜单(连接/扫描/开关)
│   ├── wallpaper-cycle.sh      # sway Alt+Ctrl+W 壁纸切换
│   ├── waybar-mono-tray.sh     # 带单色托盘代理的 waybar 启动包装
│   ├── sni-mono-proxy.py       # SNI 托盘图标单色重着色代理
│   └── win-stack.py            # Hyprland 窗口堆叠/分组切换
└── systemd/user/             # systemd 用户单元
    └── obsidian-sync.{service,timer}  # 定时跑上面的同步脚本
```

---

## 安装的内容

### macOS(Homebrew)

**Brew formulae:** `stow fish neovim fzf eza fd bat zoxide thefuck lazygit ripgrep jq gh git asdf rustup-init btop`

**Brew casks:** `alacritty ghostty raycast visual-studio-code iterm2 font-fira-code-nerd-font`

**Fish 插件(经 Fisher):** `jorgebucaran/fisher`、`PatrickF1/fzf.fish`、`jorgebucaran/fish-git-prompt`、`jethrokuan/z`、`edc/bass`

**Neovim 插件(经 lazy.nvim):** 见 [`nvim/lazy-lock.json`](nvim/lazy-lock.json) 锁定的所有插件(blink.cmp、fff、catppuccin、nvim-treesitter、conform.nvim、mason.nvim、LSP servers、octo.nvim 等)。

### Linux(Arch / Debian / Fedora)

**包:** CLI 工具与 macOS 列表基本相同,去掉 `asdf rustup-init`;Arch 还安装 `alacritty ghostty hyprland noctalia dunst wl-clipboard xclip hyprpolkitagent brightnessctl xdg-desktop-portal-hyprland grim slurp ly ttf-firacode-nerd thunar thunar-archive-plugin thunar-volman`(Debian / Fedora 仅装核心 CLI 工具,Debian 另含 `alacritty`)。Rust 工具链经 `rustup` 脚本安装,Debian 上 `fd` 软链自 `fdfind`、`eza` 从 GitHub 下载二进制。以 [`install.sh`](install.sh) 为准。

> **最小化 Linux 系统的补充依赖:** `install.sh` 暂未包含 `tmux`(Oh My Tmux! 所需)、`fcitx5`(`fcitx5-chinese-addons`、`fcitx5-gtk`、`fcitx5-qt`,中文输入法所需)以及 C 编译/解压工具(`gcc`、`make`、`unzip`,Rust 链接器 `cc`、`nvim-treesitter` 和 `mason.nvim` 所需)。如果机器上未预装,建议一并安装。

---

## 手动安装(分步)

如需精细控制或调试,按顺序执行以下命令。

### 1. 系统包

**macOS:**

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
brew install stow fish neovim fzf eza fd bat zoxide thefuck lazygit ripgrep jq gh git asdf rustup-init btop
brew install --cask alacritty ghostty raycast visual-studio-code iterm2 font-fira-code-nerd-font
```

**Arch Linux:**

```bash
sudo pacman -S --needed stow fish neovim fzf eza fd bat zoxide thefuck lazygit ripgrep jq github-cli git btop alacritty ghostty hyprland noctalia dunst wl-clipboard xclip hyprpolkitagent brightnessctl xdg-desktop-portal-hyprland grim slurp ly ttf-firacode-nerd thunar thunar-archive-plugin thunar-volman
# 补充包:tmux、中文输入法(fcitx5)、Rust 链接器及 Neovim treesitter/Mason 依赖
sudo pacman -S --needed tmux fcitx5 fcitx5-chinese-addons fcitx5-gtk fcitx5-qt gcc make unzip
# 传 --no-modify-path 避免 rustup 写入 ~/.config/fish/conf.d/rustup.fish(仓库已自带,否则会与 stow 冲突)
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
```

**Debian / Ubuntu:**

```bash
sudo apt update
sudo apt install -y stow neovim fzf fd-find bat zoxide ripgrep jq gh git btop alacritty tmux build-essential unzip
sudo add-apt-repository -y ppa:fish-shell/release-3 && sudo apt update && sudo apt install -y fish
# fd 与 bat 在 ubuntu/debian 仓库里分别叫 fdfind / batcat
sudo ln -sf "$(command -v fdfind)" /usr/local/bin/fd
sudo ln -sf "$(command -v batcat)" /usr/local/bin/bat
# eza:从 GitHub release 下载
curl -sL "https://github.com/eza-community/eza/releases/latest/download/eza-$(uname -m)-unknown-linux-gnu.tar.gz" \
  | sudo tar -xz -C /usr/local/bin eza
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
```

**Fedora:** `sudo dnf install -y stow fish neovim fzf eza fd bat zoxide ripgrep jq gh git btop tmux gcc make unzip`,Rust 同上(带 `--no-modify-path`)。

### 2. Oh My Tmux!

```bash
git clone --depth 1 https://github.com/gpakosz/.tmux.git ~/.tmux
ln -sf .tmux/.tmux.conf ~/.tmux.conf
```

### 3. 软链接 dotfiles

```bash
cd ~/works/dotfiles
mkdir -p ~/.config
# fish_variables 由 fish 原子重写(set -U 后会变成普通文件),必须排除出 stow
mkdir -p ~/.config/fish
stow --restow --target="$HOME/.config/fish" --ignore='^fish_variables$' fish

for pkg in nvim alacritty ghostty fcitx5 i3 sway waybar hypr; do
    mkdir -p "$HOME/.config/$pkg"
    stow --restow --target="$HOME/.config/$pkg" "$pkg"
done

# 例外:noctalia 的 settings.toml 在 state 目录,不在 ~/.config
mkdir -p ~/.local/state/noctalia
stow --restow --target="$HOME/.local/state/noctalia" noctalia

# 例外:tmux 的 .tmux.conf.local 直接放在家目录
stow --restow --target="$HOME" tmux
```

Linux 上若安装了 `ly`,需单独部署 `ly/config.ini`(目标在 `/etc/ly`,需 `sudo`,参见[显示管理器:ly](#显示管理器ly仅-linux))。

### 4. Fish 插件

本仓库**已内置(vendored)** Fisher 与全部 4 个插件在 `fish/functions/` 和 `fish/conf.d/` 下,第 3 步 `stow` 后即生效。写入 `fish_plugins` 后无需再跑 `fisher update` —— Fisher 4 不会覆盖已存在文件,对 vendored 仓库执行会报 `conflicting files`:

```bash
# 写入插件列表
cat > ~/.config/fish/fish_plugins <<'EOF'
PatrickF1/fzf.fish
jorgebucaran/fish-git-prompt
jethrokuan/z
edc/bass
EOF

# 仅在非 vendored 环境下执行 fisher update:
if [ ! -f ~/.config/fish/functions/__z.fish ]; then
    fish -c "curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher update"
fi
```

### 5. Neovim 插件

首次打开 `nvim` 即可,`lazy.nvim` 会自动检测 `lua/plugins/` 下所有插件并安装。
也可手动同步:

```bash
nvim --headless "+Lazy! sync" +qa
```

### 6. 代理 / 输入法环境变量(可选)

`fish/conf.d/_99_dotfiles_env.fish` 已纳入仓库(也会由 `install.sh` 写入),代理变量默认注释,Linux 上的 `fcitx` 输入法变量默认启用。
按需取消注释代理行,例如:

```fish
set -gx http_proxy http://127.0.0.1:7897
set -gx https_proxy http://127.0.0.1:7897
set -gx all_proxy socks5://127.0.0.1:7897
```

---

## 附加组件

### Obsidian ↔ Google Drive 同步(仅 Linux)

前提:已配置 rclone remote `gdrive`。仓库需位于 `~/dotfiles`(systemd 单元用绝对路径)。

```bash
mkdir -p ~/.config/systemd/user
ln -s ~/dotfiles/systemd/user/obsidian-sync.service ~/.config/systemd/user/
ln -s ~/dotfiles/systemd/user/obsidian-sync.timer   ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now obsidian-sync.timer
```

日志在 `~/.local/state/obsidian-sync.log`。批量整理 vault 前先停 timer,操作顺序见 `scripts/obsidian-gdrive-sync.sh` 头部注释。

### Agent 漂浮窗(仅 Linux / sway & Hyprland)

`sway/config` 里 `Alt+G` 绑定 `scripts/agent-float-toggle.sh`:未启动则拉起 `pi`,已启动则在 scratchpad 显示/隐藏。`hypr/hyprland.lua` 用 `special:agent` 工作区绑定了同一按键。

> **路径提示:** 多处 Linux 配置(`sway/config`、`hypr/hyprland.lua`、`scripts/waybar-mono-tray.sh`、`noctalia/settings.toml`)目前硬编码了 `/home/peter/dotfiles/scripts/...` 和 `/home/peter/hyprland_wallpapers` 而非 `$HOME/works/dotfiles`。如用户名或仓库位置不同,需相应修改路径。

### 显示管理器:ly(仅 Linux)

`install.sh` 把 `ly/config.ini` 软链到 `/etc/ly/config.ini`(原厂配置保留为
`config.ini.orig`),自动禁用冲突的其它显示管理器(如 `lightdm` / `gdm` / `sddm`
等 `display-manager.service`)和 `getty@tty2.service`,再启用 `ly@tty2.service`。
登录界面用方向键选一次 **Hyprland** 即可(`save = true` 会记住)。裸 tty1 登录
仍从 `fish/config.fish` 末尾自动启动 sway;ly 会话会设置 `XDG_SESSION_DESKTOP`,
自动跳过该回退。

### 壁纸(Linux / Noctalia)

`noctalia/settings.toml` 从 `~/hyprland_wallpapers` 读取壁纸,每次启动随机换一张。先把壁纸库克隆到该位置:

```bash
git clone --depth=1 https://github.com/Ajaymanikandan0x/hyprland_wallpapers.git ~/hyprland_wallpapers
```

### 机密文件(不入库)

`fish/conf.d/local.fish` 已加入 `.gitignore`:私钥、API token 等真实值只存在本机。
新机器上复制 `local.fish.example` 为 `local.fish` 并填入真实值;sway 的
voice-type 令牌同样从这里导出(环境变量)。

---

## 平台差异

| 组件 | macOS | Linux |
|---|---|---|
| 包管理器 | Homebrew | pacman / apt / dnf |
| 窗口管理器 | Raycast | i3 / Sway / Hyprland |
| 状态栏 | macOS 菜单栏 | Waybar / Noctalia |
| 终端 | Alacritty / Ghostty | Alacritty / Ghostty |
| Fish 路径 | `/opt/homebrew/bin/fish`(arm64) | `/usr/bin/fish` |
| Rust | `rustup-init`(brew) | `rustup`(脚本) |
| 附加脚本 | — | agent 漂浮窗、Obsidian 同步 |

`config.fish` 用 `uname -s` 自动分支,共用一份配置。

---

## 验证安装

```bash
# 检查版本
fish --version
nvim --version | head -1
alacritty --version
ghostty +version
stow --version
tmux -V
rustc --version

# 关键命令应存在
command -v fzf eza fd bat zoxide lazygit gh

# 重启 fish
exec fish

# neovim 插件状态(交互查看;或用 --headless "+Lazy! check" +qa)
nvim +":Lazy"

# LSP server(交互查看)
nvim +":Mason"
```

---

## 卸载

```bash
cd ~/works/dotfiles
for pkg in fish nvim alacritty ghostty fcitx5 i3 sway waybar hypr; do
    stow --delete --target="$HOME/.config/$pkg" "$pkg"
done
stow --delete --target="$HOME/.local/state/noctalia" noctalia
stow --delete --target="$HOME" tmux
rm -rf ~/.tmux ~/.tmux.conf

# ly 显示管理器(Linux)
sudo systemctl disable ly@tty2.service
sudo rm -f /etc/ly/config.ini
[ -f /etc/ly/config.ini.orig ] && sudo mv /etc/ly/config.ini.orig /etc/ly/config.ini

# Obsidian 同步(Linux)
systemctl --user disable --now obsidian-sync.timer
rm -f ~/.config/systemd/user/obsidian-sync.{service,timer}
```

系统包用对应包管理器卸载:`brew uninstall <pkg>` / `sudo pacman -Rns <pkg>` / `sudo apt remove <pkg>`。

---

## 故障排查

- **stow 报错 `existing target is not a symlink`** — 目标目录里已有同名文件,先 `stow --delete` 或手动备份后删除。全新 Linux 机器上,`rustup` 若未加 `--no-modify-path` 会生成 `~/.config/fish/conf.d/rustup.fish`,需先删除再执行 `stow`(仓库已自带 `fish/conf.d/rustup.fish`)。
- **fisher 找不到 / `conflicting files`** — Fisher 4 与插件已 vendored 在 `fish/functions/` 和 `fish/conf.d/`,`stow` 后即生效,无需运行 `fisher update`。
- **nvim 插件装不上** — 检查 `git`、`gcc`/`make`/`unzip`、网络和代理;用同步模式重试:`nvim --headless "+Lazy! clean" "+Lazy! install" +qa`。
- **alacritty 字体方块** — 确认已安装 FiraCode Nerd Font(macOS 为 `font-fira-code-nerd-font`,Arch Linux 为 `ttf-firacode-nerd`)。
- **Obsidian 同步失败** — 看 `~/.local/state/obsidian-sync.log`;授权过期则 `rclone config reconnect gdrive:`;基线损坏用 `obsidian-gdrive-sync.sh --resync`。
- **`df -h` 卡死 / Google Drive 挂载卡住** — Tailscale MagicDNS (`100.100.100.100`) 间歇性解析失败,rclone 挂载堵死 FUSE 请求队列,`df` 卡在 statfs 上。根治:`sudo tailscale set --accept-dns=false`(回到系统默认 DNS,代价是 MagicDNS 域名不可用),或在 tailnet 管理后台把全局 DNS 设成稳定的公共解析(1.1.1.1 / 8.8.8.8)。临时解锁:`systemctl --user restart gdrive-mount.service`;`df -h -x fuse.rclone` 不碰该挂载。
