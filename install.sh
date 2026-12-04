#!/bin/bash
# ============================================================
# ARTEX 增强版 · 一键部署脚本（全新 Ubuntu/Debian 服务器）
#
# 用法（在服务器 root 下执行一条命令）：
#   curl -fsSL https://raw.githubusercontent.com/yingzi-max/artex-enhanced/main/install.sh | bash
#
# 或手动：
#   git clone https://github.com/yingzi-max/artex-enhanced && cd artex-enhanced && bash install.sh
#
# 完成后输出：网站地址 / 账号 / 管理密码（密码只打印一次，同时存文件）
# ============================================================
set -euo

PORT=${PORT:-8787}
APP_DIR=/opt/artex2
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PG_PASS="$(head -c 24 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 16)"
ADMIN_PASS="$(head -c 24 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 16)"
CRED_FILE="$APP_DIR/credentials.txt"

log() { printf '\033[1;32m[install]\033[0m %s\n' "$*"; }

# ---------- 1. 装 Docker ----------
if ! command -v docker >/dev/null 2>&1; then
  log "安装 Docker…"
  export DEBIAN_FRONTEND=noninteractive
  curl -fsSL https://get.docker.com | sh
  systemctl enable --now docker
fi
docker info >/dev/null 2>&1 || { echo "docker 不可用"; exit 1; }
log "Docker OK"

# ---------- 2. 起 PostgreSQL ----------
# 一键部署语义 = 全新实例：清掉旧容器与数据卷（重复执行会重置数据库！）
docker rm -f artex-pg >/dev/null 2>&1 || true
docker volume rm artex-pgdata >/dev/null 2>&1 || true
docker run -d --name artex-pg --restart=always \
  -e POSTGRES_PASSWORD="$PG_PASS" \
  -e POSTGRES_DB=artex \
  -p 127.0.0.1:5432:5432 \
  -v artex-pgdata:/var/lib/postgresql/data \
  postgres:16-alpine >/dev/null
for i in $(seq 1 30); do
  docker exec artex-pg pg_isready -U postgres >/dev/null 2>&1 && break
  sleep 1
done
log "PostgreSQL ready"

# ---------- 3. 部署程序 ----------
mkdir -p "$APP_DIR"
if [ -f "$SCRIPT_DIR/artex" ] && [ "$SCRIPT_DIR" != "$APP_DIR" ]; then
  cp "$SCRIPT_DIR/artex" "$APP_DIR/artex"
  cp -r "$SCRIPT_DIR/skills" "$APP_DIR/skills" 2>/dev/null || true
  cp -r "$SCRIPT_DIR/wordlists" "$APP_DIR/wordlists" 2>/dev/null || true
  cp -r "$SCRIPT_DIR/kb" "$APP_DIR/kb" 2>/dev/null || true
elif [ ! -f "$APP_DIR/artex" ]; then
  log "下载发布包…"
  curl -fsSL "https://raw.githubusercontent.com/yingzi-max/artex-enhanced/main/artex-release.tar.gz" -o /tmp/artex-release.tar.gz
  tar -xzf /tmp/artex-release.tar.gz -C "$APP_DIR"
fi
chmod +x "$APP_DIR/artex"

# ---------- 4. systemd 服务（重启自拉起） ----------
cat > /etc/systemd/system/artex.service <<EOF
[Unit]
Description=ARTEX enhanced pentest platform
After=docker.service network.target
[Service]
WorkingDirectory=$APP_DIR
Environment=ARTEX_PG_DSN=postgres://postgres:$PG_PASS@127.0.0.1:5432/artex?sslmode=disable
ExecStart=$APP_DIR/start.sh -addr :$PORT -data $APP_DIR/data
Restart=on-failure
RestartSec=5
[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now artex >/dev/null 2>&1 || true
systemctl restart artex
for i in $(seq 1 30); do
  curl -sf -o /dev/null "http://127.0.0.1:$PORT/" && break
  sleep 1
done

# ---------- 5. 初始化管理员密码（只首次） ----------
sleep 3
INIT_RESP=$(curl -sf -X POST "http://127.0.0.1:$PORT/api/auth/init" \
  -H 'Content-Type: application/json' \
  -d "{\"password\":\"$ADMIN_PASS\"}" 2>/dev/null || echo "")
if echo "$INIT_RESP" | grep -q '"token"'; then
  echo "已设置管理密码"
else
  log "管理密码已存在（重复部署时保留旧密码，见 $CRED_FILE 或重置）"
  ADMIN_PASS="(已保留旧密码，见 $APP_DIR/credentials.txt 或 /api/auth/change-password)"
fi

# ---------- 6. 输出交付信息 ----------
mkdir -p "$APP_DIR"
cat > "$CRED_FILE" <<EOF
网站: http://$(curl -sf https://api.ipify.org || echo "服务器IP"):$PORT
账号: ARTEX
密码: $ADMIN_PASS
数据库: postgres://postgres:$PG_PASS@127.0.0.1:5432/artex
EOF
PUBLIC_IP=$(curl -sf https://api.ipify.org || echo "服务器IP")
cat <<SUMMARY
============================================
 ✅ ARTEX 增强版部署完成
============================================
 网站 : http://$PUBLIC_IP:$PORT
 账号 : ARTEX
 密码 : $ADMIN_PASS
--------------------------------------------
 首次登录后：
 1. 系统 → LLM → 新建渠道（OpenAI 格式填 key）
 2. 功能 → 任务 → 新建任务（填目标即可自动开打）
 凭证已保存: $CRED_FILE
 查看状态 : systemctl status artex
 查看日志 : journalctl -u artex -f
============================================
SUMMARY
