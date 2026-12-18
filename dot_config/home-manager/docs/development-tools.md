# 开发工具

共享基础环境由 Nix 安装：

```text
git
neovim
rustup
uv
lazygit
yazi / ya / yy
starship
fzf
zoxide / z
```

纯 Shell profile 不依赖宿主系统预装 Rust。`rustup` 由 Nix 安装，提供 `rustup` 以及 `cargo`、`rustc`、`rustfmt`、`clippy` 等代理；工具链和组件由 rustup 管理，存放在 `~/.rustup`，版本不受 `flake.lock` 锁定。首次安装：

```bash
rustup toolchain install stable
```

默认 profile 包含 `cargo`、`rustc`、`rust-std`、`rust-docs`、`rustfmt`、`clippy`。

更新工具链：

```bash
rustup update
```

Home Manager 只安装这些 Shell 工具，不管理 Bash 配置，也不会自动加载 completion 或 shell integration。可选配置见 [`scripts/bashrc.example.sh`](../scripts/bashrc.example.sh)；`uv` 不需要额外初始化。

Go 和 Node.js 不由 Nix 安装，版本在 `~/.config/mise/config.toml` 中声明并由 `mise` 管理。首次安装或更新声明的工具：

```bash
mise install
```

Python 由 `uv` 管理，不在 `mise` 中声明。安装需要的 Python 版本：

```bash
uv python install 3.14
```

确认命令来源：

```bash
type -a cargo
type -a rustc
type -a go
type -a python
type -a uv
type -a nvim
```

## Cargo 用户工具

`cargo install` 写入 `~/.cargo/bin`，不写入 Nix store；该目录只放 cargo 用户工具，不要放置 `rustup` 代理，否则会遮蔽 Nix profile 里的 rustup。当前仓库提供的可选脚本会安装或检查：

```text
cargo-binstall
cargo-update
zellij
ripgrep / rg
fd-find / fd
```

执行：

```bash
~/.config/home-manager/scripts/install-tools.sh
```

脚本优先使用预编译包，失败时使用 `cargo install --locked`。这些工具的版本不由 `flake.lock` 锁定；如果需要严格复现，应改为把具体工具加入 Nix module，而不是依赖脚本。

## PATH 冲突

同名命令可能同时存在于 Nix、Cargo 和 Go 用户目录。Shell 按 `PATH` 顺序选择，先确认来源再处理：

```bash
type -a rg
type -a fd
type -a yazi
type -a ya
type -a yy
type -a starship
type -a fzf
type -a zoxide
type -a z
type -a go
```

不要为了覆盖一个同名命令，直接删除另一个包或修改系统目录。应在对应的包管理层更新或移除它。
