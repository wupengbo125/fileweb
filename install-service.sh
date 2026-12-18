#!/usr/bin/env bash
# 安装 fileweb 为 systemd 用户服务：开机自启 + 崩溃自动重启
set -e

SRC_DIR="$(cd "$(dirname "$0")" && pwd)"
UNIT_DIR="$HOME/.config/systemd/user"
ENV_FILE="$HOME/.config/fileweb.env"

mkdir -p "$UNIT_DIR" "$HOME/.logs"

# 首次安装：从 dotfiles 迁移密码，之后只读本地 env，不再依赖 dotfiles
if [ ! -f "$ENV_FILE" ]; then
    pw=""
    if [ -f "$HOME/onespace/github/dotfiles/rc/bash/exports" ]; then
        pw="$(. "$HOME/onespace/github/dotfiles/rc/bash/exports" >/dev/null 2>&1; printf '%s' "$common_password")"
    fi
    {
        echo "ONE_FILES_PASSWORD=\"$pw\""
        echo "ONE_FILES_ROOT=\"$HOME/onespace/github\""
        echo "ONE_FILES_PORT=8766"
    } > "$ENV_FILE"
    chmod 600 "$ENV_FILE"
    echo "已生成 $ENV_FILE"
fi

systemctl --user stop fileweb.service 2>/dev/null || true
cp "$SRC_DIR/fileweb.service" "$UNIT_DIR/fileweb.service"
systemctl --user daemon-reload
systemctl --user enable --now fileweb.service
systemctl --user status fileweb.service --no-pager | head -8
