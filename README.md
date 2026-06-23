# dotfiles

个人 dotfiles 仓库，第一版只管理 tmux。目标是在 macOS 主力机和 3-5 台 Debian/Ubuntu VPS 上，用 GNU Stow 快速复现一致的 tmux 体验。

> Warning: 不要盲目使用任何 dotfiles。请先阅读脚本和配置，确认它们符合你的工作流。本仓库不会自动安装系统依赖、不会执行 `sudo`、不会覆盖已有文件。

## 设计原则

- Public repo：不提交 secrets、主机名、内网路径、token、私有 SSH 信息。
- macOS 主力，Linux VPS 兼容：核心配置跨平台，机器差异放到本地覆盖文件。
- Stow 管理：仓库结构按模块组织，未来可扩展 zsh、Git、Ghostty/Kitty。
- 安装保守：只检查依赖并提示安装命令，不自动 `brew install`、`apt install` 或 `chsh`。

## 目录结构

```text
.
├── install.sh
├── scripts/
│   └── tmux/
│       ├── check.sh
│       └── install.sh
└── tmux/
    └── .config/
        └── tmux/
            ├── tmux.conf
            ├── plugins.conf
            ├── status.conf
            └── scripts/
                └── load-average.sh
```

## 安装

先安装系统依赖：

```bash
# macOS
brew install git stow tmux zsh

# Debian / Ubuntu
sudo apt update
sudo apt install git stow tmux zsh
```

Clone 仓库：

```bash
git clone https://github.com/<your-name>/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

检查并安装 tmux 模块：

```bash
./install.sh
```

脚本会执行：

- 检查 `git`、`stow`、`tmux`、`zsh`
- 检查 `tmux-256color` terminfo
- 通过 `stow tmux` 链接配置到 `~/.config/tmux`
- 缺少 TPM 时 clone 到 `~/.tmux/plugins/tpm`

首次进入 tmux 后，按 `Ctrl-b I` 安装插件。

## 更新

每台机器手动更新：

```bash
cd ~/dotfiles
git pull
./install.sh
```

在 tmux 中更新插件：

```text
Ctrl-b U
```

## tmux 使用约定

- Prefix：`Ctrl-b`
- Reload：`Ctrl-b r`
- 分屏：
  - `Ctrl-b |`：左右分屏
  - `Ctrl-b -`：上下分屏
  - 默认 `%` 和 `"` 也保留，并继承当前目录
- Pane 导航：`Ctrl-b h/j/k/l`
- Copy mode：`Ctrl-b [`，`v` 选择，`y` 复制
- Resurrect：
  - `Ctrl-b Ctrl-s`：保存 session 布局
  - `Ctrl-b Ctrl-r`：恢复 session 布局

## 插件

插件通过 TPM 管理：

- `tmux-plugins/tpm`
- `tmux-plugins/tmux-sensible`
- `catppuccin/tmux#v2.3.0`
- `tmux-plugins/tmux-resurrect`
- `tmux-plugins/tmux-yank`
- `tmux-plugins/tmux-cpu`

Catppuccin 使用新版配置项 `@catppuccin_flavor`。如果你迁移自旧配置，注意不是旧拼写 `@catppuccin_flavour`。

## 剪贴板与终端

配置启用 tmux 的 `set-clipboard on`，并通过 `tmux-yank` 增强 copy-mode 复制。

建议在 Ghostty 或 Kitty 中允许 OSC52 写入剪贴板。你的 VPS 是自管可信环境时，可以按需在终端层开启更宽松的剪贴板策略；tmux 配置本身只主动写入剪贴板，不主动读取剪贴板。

## 本地覆盖

如需每台机器的私有配置，创建：

```bash
~/.config/tmux/local.conf
```

例如：

```tmux
# 只在某台机器上覆盖状态栏或插件参数
set -g status-position top
```

不要把 `local.conf` 放进 public repo。

## 常见问题

### Stow 报冲突怎么办？

脚本不会覆盖已有文件。请手动检查冲突路径，确认旧文件是否需要备份或迁移，再重新运行：

```bash
stow --dir="$HOME/dotfiles" --target="$HOME" --verbose --simulate tmux
```

### VPS 上颜色异常怎么办？

优先检查：

```bash
tmux -V
infocmp tmux-256color
echo "$TERM"
```

Debian/Ubuntu 如缺少 terminfo，可尝试：

```bash
sudo apt install ncurses-term
```

### tmux 中没有 zsh 怎么办？

本配置会让新 pane 进入 `zsh -l`。如果某台机器没有 zsh，先安装 zsh，或在本机 `~/.config/tmux/local.conf` 覆盖 `default-command`。

## 参考

- [mathiasbynens/dotfiles](https://github.com/mathiasbynens/dotfiles)：借鉴风险提示、私有覆盖和 bootstrap/update 文档模式；不采用其覆盖式 rsync 安装。
- [catppuccin/tmux](https://github.com/catppuccin/tmux)
- [tmux-plugins/tpm](https://github.com/tmux-plugins/tpm)
- [tmux-plugins/tmux-resurrect](https://github.com/tmux-plugins/tmux-resurrect)
- [tmux-plugins/tmux-yank](https://github.com/tmux-plugins/tmux-yank)
- [tmux-plugins/tmux-cpu](https://github.com/tmux-plugins/tmux-cpu)
