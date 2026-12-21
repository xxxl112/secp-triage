# secp-triage · 1.4.1

学校平台生产环境的问题排查助手。**只读 + 脱敏**：不写业务数据、不发消息，输出默认把手机号、用户编号、token、接口路径、库表名隐去。

单文件 Python CLI，只用标准库，Python 3.8+ 即可。

## 安装

**Windows（PowerShell 里粘这一行）**

```powershell
irm https://gh-proxy.com/https://raw.githubusercontent.com/xxxl112/secp-triage/main/install-windows.ps1 | iex
```

装到 `%USERPROFILE%\bin`（并加入用户 PATH）：`secp-triage-CLI.py` + 启动器 `secp-triage-CLI.cmd`，SKILL.md 落在 `%USERPROFILE%\.agents\skills\secp-triage\`。

**macOS / Linux**

```bash
curl -fsSL https://gh-proxy.com/https://raw.githubusercontent.com/xxxl112/secp-triage/main/install.sh | sh
```

装到 `~/bin/secp-triage-CLI`，SKILL.md 落在 `~/.agents/skills/secp-triage/SKILL.md`。自定义位置：

```bash
BIN_DIR=/usr/local/bin SKILL_DIR=~/.claude/skills/secp-triage \
  sh -c 'curl -fsSL https://gh-proxy.com/https://raw.githubusercontent.com/xxxl112/secp-triage/main/install.sh | sh'
```

不想用一行命令：下载仓库 zip → 解压 → macOS 双击 `install.command`（或 `bash install.sh`）；Windows 在该目录跑 `powershell -ExecutionPolicy Bypass -File .\install-windows.ps1`。

### 下载镜像

地址里的 `https://gh-proxy.com/https://raw.githubusercontent.com/xxxl112/secp-triage/main` 是一个加速前缀，换成下面任一等价基址都能用：

| 基址 | 说明 |
|---|---|
| `https://gh-proxy.com/https://raw.githubusercontent.com/xxxl112/secp-triage/main` | 默认，国内多数网络可通 |
| `https://cdn.jsdelivr.net/gh/xxxl112/secp-triage@main` | jsDelivr；部分内网会重置连接 |
| `https://raw.githubusercontent.com/xxxl112/secp-triage/main` | 官方源；国内常被阻断 |

安装脚本内部已按上表顺序自动回退，脚本自身下载失败时才需要手动换基址；也可以把自己的镜像地址通过 `SECP_DIST_BASE`（Windows：`$env:SECP_DIST_BASE`）指过去。

## 装完先自检

```bash
secp-triage-CLI about      # 能力清单
secp-triage-CLI doctor     # 环境自检（含脱敏回归）
```

`doctor` 会检查 Python 版本、base 地址、会话、运营凭据、Playwright，并跑一次脱敏自检；会话/凭据未配置只影响对应子命令，不算失败。

## 进学校会话（三选一）

```bash
secp-triage-CLI login --school 学校关键词
secp-triage-CLI login --token-file token.txt
SECP_TOKEN=... SECP_ORG_ID=... SECP_CAMPUS_ID=...
```

一次配置、以后直用（凭据只存本机 `~/.config/secp-triage/ops.json`，权限 0600）：

```bash
secp-triage-CLI config set-ops --user 账号 --pwd 密码 --org-name 机构名
secp-triage-CLI config show
```

可覆盖的环境变量：`SECP_BASE`（平台地址）、`SECP_TOKEN`、`SECP_ORG_ID`、`SECP_CAMPUS_ID`、`SECP_TRIAGE_HOME`（配置目录）。

## 装成 AI 客户端的 Skill

SKILL.md 已在安装时落到 `~/.agents/skills/secp-triage/`。若你用的客户端读别的目录，把 `SKILL.md` 复制进去即可：

| 客户端 | 目录 |
|---|---|
| 通用 / 豆包 / WorkBuddy | `~/.agents/skills/secp-triage/` |
| Claude Code | `~/.claude/skills/secp-triage/` |
| 其它（Cursor / Cline / Roo 等） | 其项目内各自的 skills 目录 |

前提是该客户端既能读本地 skill 目录、又能执行本地命令；只有文件权限、不能执行命令的，只能当说明书用。

## 说明

- **只读**：不写生产数据、不发消息；输出默认脱敏。
- **不含凭据**：本仓库无账号、密码、token；凭据只存在使用者本机的 `~/.config/secp-triage/`。
- 平台基地址默认值写在 CLI 里，可用 `SECP_BASE` 覆盖，指向自己的环境。

## 文件

| 文件 | 说明 |
|---|---|
| `secp-triage-CLI` | 主程序（单文件，Python 3.8+，仅标准库） |
| `SKILL.md` | AI 客户端用的 skill 说明 |
| `install.sh` / `install.command` | macOS / Linux 安装（后者可双击） |
| `install-windows.ps1` | Windows 安装 + PATH 注册 + Python 探测 |
| `VERSION` | 当前版本 |
