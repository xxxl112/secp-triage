#!/usr/bin/env sh
# secp-triage 安装脚本（macOS / Linux）
# 用法：
#   本地：sh install.sh
#   远程：curl -fsSL https://cdn.jsdelivr.net/gh/xxxl112/secp-triage@main/install.sh | sh
# 可覆盖：BIN_DIR / SKILL_DIR / SECP_DIST_BASE
set -eu

GH_BASE="https://raw.githubusercontent.com/xxxl112/secp-triage/main"
# 按顺序尝试：自定义镜像 → jsDelivr → gh-proxy 加速 → GitHub raw
BASES="${SECP_DIST_BASE:-https://cdn.jsdelivr.net/gh/xxxl112/secp-triage@main}"
BASES="$BASES https://gh-proxy.com/$GH_BASE $GH_BASE"
BIN_DIR="${BIN_DIR:-$HOME/bin}"
SKILL_DIR="${SKILL_DIR:-$HOME/.agents/skills/secp-triage}"

HERE=$(dirname "$0" 2>/dev/null || echo .)

fetch() {
  # $1 = 仓库内文件名, $2 = 目标路径
  if [ -f "$HERE/$1" ] && [ "$(wc -c < "$HERE/$1" | tr -d ' ')" -gt 1000 ]; then
    cp "$HERE/$1" "$2"
    return 0
  fi
  for base in $BASES; do
    if curl -fsSL --max-time 60 "$base/$1" -o "$2" 2>/dev/null && [ -s "$2" ]; then
      return 0
    fi
  done
  echo "下载失败：$1（可设 SECP_DIST_BASE 指向可用镜像）" >&2
  return 1
}

mkdir -p "$BIN_DIR" "$SKILL_DIR"
fetch secp-triage-CLI "$BIN_DIR/secp-triage-CLI"
chmod 755 "$BIN_DIR/secp-triage-CLI"
fetch SKILL.md "$SKILL_DIR/SKILL.md"

echo "CLI   : $BIN_DIR/secp-triage-CLI"
echo "SKILL : $SKILL_DIR/SKILL.md"

case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo "提示：$BIN_DIR 不在 PATH，可加一行： export PATH=\"$BIN_DIR:\$PATH\"" ;;
esac

"$BIN_DIR/secp-triage-CLI" about || true
