# Linux 用户软件环境

这套配置用 Nix 和 Home Manager 安装 Linux 用户软件。桌面配置文件和其他应用配置由外部配置工具提供；本目录只负责软件 profile 和 Home Manager 激活。

当前支持 `x86_64-linux`。桌面 profile 适用于已经有图形驱动和 Wayland 会话的 Linux 主机；纯 Shell profile 不安装任何 Wayland 或桌面软件。

## 快速开始

### 1. 安装 Nix

Ubuntu、Fedora、Arch 等使用 systemd 的 Linux 主机推荐 daemon 模式：

```bash
curl -L https://nixos.org/nix/install -o /tmp/install-nix
less /tmp/install-nix
sh /tmp/install-nix --daemon
rm /tmp/install-nix
```

关闭并重新打开终端，然后启用 flakes：

```bash
mkdir -p ~/.config/nix
printf '%s\n' 'experimental-features = nix-command flakes' > ~/.config/nix/nix.conf
nix --version
systemctl status nix-daemon.socket
```

如果当前 Shell 找不到刚安装的 `nix`，重新打开终端，不要在旧 Shell 中继续执行后续命令。

### 2. 选择 profile

先进入已经部署好的配置目录：

```bash
cd ~/.config/home-manager
nix eval --json '.#homeConfigurations' --apply builtins.attrNames
```

当前 profile：

| Profile | 类型 | 用户 |
| --- | --- | --- |
| `kryond@iv-ufs` | 桌面 | `kryond` |
| `bingcoke@home` | 桌面 | `bingcoke` |
| `kryond@iv-ufs-shell` | 纯 Shell | `kryond` |
| `bingcoke@home-shell` | 纯 Shell | `bingcoke` |

profile 名称不是自动探测结果。它决定 Home Manager 使用的用户名和 home 目录；新用户或新目录需要先增加对应的 `hosts/*.nix` 和 flake 输出，详见 [profile 说明](docs/profiles.md)。

### 3. 首次构建和应用

先只构建，确认配置可以求值并下载依赖：

```bash
PROFILE=bingcoke@home
nix run github:nix-community/home-manager -- \
  build --flake ".#$PROFILE"
nix run github:nix-community/home-manager -- \
  switch --flake ".#$PROFILE"
```

首次切换桌面 profile 时，Home Manager 可能会提示执行类似下面的命令，把 Nix GPU 库注册到宿主系统：

```bash
nix-gpu-setup
```

该命令只需在首次安装或 GPU 库更新后执行一次。它会自己请求 sudo，并调用当前 profile 里的 `non-nixos-gpu-setup`。它创建 `/run/opengl-driver`，不会修改宿主 glibc，也不会给系统 GUI 应用注入 `LD_LIBRARY_PATH`。

纯 Shell profile 不导入 GPU 和桌面模块：

```bash
PROFILE=bingcoke@home-shell
nix run github:nix-community/home-manager -- \
  build --flake ".#$PROFILE"
nix run github:nix-community/home-manager -- \
  switch --flake ".#$PROFILE"
```

`switch` 成功后，`home-manager` 通常已经在用户 profile 中可用。Rust 由 Nix 安装的 `rustup` 管理，不依赖宿主系统预装 Rust：`rustup` 本身由 Nix 提供，工具链和组件（`cargo`、`rustc`、`rustfmt`、`clippy` 等）由 rustup 安装到 `~/.rustup`。

Cargo 用户工具脚本是可选步骤：

```bash
~/.config/home-manager/scripts/install-tools.sh
```

该脚本安装到 `~/.cargo/bin`，不属于 Nix store；需要单独更新或删除时按 [开发工具说明](docs/development-tools.md) 处理。

Home Manager 不管理 `~/.bashrc`、`~/.bash_profile` 或 `~/.profile`。可选的 Bash 工具集成示例位于 [`scripts/bashrc.example.sh`](scripts/bashrc.example.sh)。需要完整启用示例时，由用户自己的 `~/.bashrc` 主动加载：

```bash
. "$HOME/.config/home-manager/scripts/bashrc.example.sh"
```

也可以只复制其中需要的 `fzf`、`starship`、`yazi` 或 `zoxide` 配置。`zoxide` 初始化后提供 `z` 命令用于快速跳转目录。示例默认不启用 `mise activate bash`，因为它会为每个新 Shell 运行一次外部进程；需要自动切换工具版本时再取消对应注释。

### 4. 在 GDM 中登录 Nix Niri

桌面 profile 首次 `switch` 成功后，安装 Nix Niri 登录入口：

```bash
niri-desktop install
```

这个命令内部会调用 `sudo`，把 Nix 生成的 Niri 会话文件安装到 GDM 的系统会话目录。注销当前会话，在 Ubuntu 登录界面点击齿轮图标，选择 `Nix Niri` 后登录。系统自带的 desktop 文件不会被修改。

卸载 Nix Niri 登录入口：

```bash
niri-desktop uninstall
```

Home Manager 更新 Niri 会话文件后，重新执行 `niri-desktop install`。

### 5. 桌面主机的人工收尾

Nix 已经安装桌面软件，但以下两项依赖新主机的宿主系统或显示器硬件，需要手动执行：

```bash
noctalia-host-auth check
noctalia-host-auth install
noctalia-host-auth test
```

认证桥的宿主依赖和故障处理见 [Noctalia 宿主认证](docs/noctalia-host-auth.md)。新电脑的显示器型号、排列和缩放比例需要重新确认，见 [显示器配置](docs/displays.md)。GTK/Qt 主题首次配置和字体检查见 [Noctalia GTK/Qt 主题与字体](docs/noctalia-theme.md)。

需要 Clash Verge 的 TUN 模式时，再执行一次宿主服务安装；命令会请求 sudo，服务随后由 systemd 管理并随系统启动：

```bash
clash-tun-setup
```

安装、检查和删除的说明见 [Clash Verge TUN 模式](docs/clash-tun.md)。

纯 Shell 主机不需要执行这些桌面步骤。

### 可选：开放 USB 键盘刷写权限

在 Linux 上执行 `chezmoi apply` 后，若 USB udev 规则尚未安装或已过期，会输出安装命令。只有主动运行该命令才会请求 sudo 并安装规则：

```bash
~/.config/home-manager/scripts/install-usb-firmware-udev-rules.sh
```

规则文件位于 `~/.config/home-manager/udev/99-usb-firmware-permissions.rules`。安装后会向本机所有用户开放 USB/libusb、USB HID 和 USB 串口设备节点的读写权限，不限于键盘；不修改 USB 存储设备的块设备权限。

## 日常操作

修改 Nix 文件后，先构建再应用：

```bash
PROFILE=bingcoke@home
home-manager build --flake ".#$PROFILE"
home-manager switch --flake ".#$PROFILE"
```

纯 Shell profile 使用同样的命令，但选择对应的 `-shell` profile。完整的更新、锁文件、generation 和回滚规则见 [日常运维](docs/operations.md)。

查看软件和 generation：

```bash
home-manager packages
home-manager generations
```

## 所有权边界

- Nix/Home Manager：安装用户软件、Rust 工具链和开发辅助工具，以及当前 profile 声明的生成文件。桌面 profile 还管理当前用户的 PipeWire、pipewire-pulse、WirePlumber 和 filter-chain 服务及音频 socket；同一用户的所有会话共用这套 Nix 音频栈，不限于 Niri。未应用本配置的其他用户仍使用宿主音频服务。
- `mise`：管理 Go 和 Node.js 版本；`uv`：管理 Python 版本与 Python 项目环境。
- 宿主发行版：内核、GPU 驱动、设备节点、systemd、PAM、polkit 和其他 root 级系统组件。
- 外部配置管理：Niri、Noctalia、Neovim、终端、Shell 和 Git 配置文件。Home Manager 安装 Shell 工具，但不生成 Bash 配置文件。

同一个配置文件只能由一个工具管理。Home Manager 报 `Existing file would be clobbered` 时，不要直接删除文件，先根据 [profile 和冲突说明](docs/profiles.md) 确认它的归属。

## 文档

- [前置条件](docs/prerequisites.md)
- [Profile 和新主机](docs/profiles.md)
- [显示器配置](docs/displays.md)
- [Noctalia 宿主认证](docs/noctalia-host-auth.md)
- [Noctalia GTK/Qt 主题与字体](docs/noctalia-theme.md)
- [Clash Verge TUN 模式](docs/clash-tun.md)
- [开发工具](docs/development-tools.md)
- [日常运维、更新和回滚](docs/operations.md)
- [用户级音频服务](docs/audio.md)
- [上游问题与本地绕过跟踪](docs/upstream-workarounds.md)
