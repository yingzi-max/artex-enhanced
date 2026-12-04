#!/bin/bash
# ============================================================
# ARTEX 0.4.8 一键部署脚本（全新 Ubuntu/Debian 服务器，root 执行）
#
# 用法：
#   curl -fsSL https://raw.githubusercontent.com/yingzi-max/artex-enhanced/main/install.sh | bash
# 或手动：
#   git clone https://github.com/yingzi-max/artex-enhanced && cd artex-enhanced && bash install.sh
#
# 完成后输出：访问链接（含门控）/ 门控密码 / admin 密码 / 机器码
# 注意：本版本需要「机器码 → 授权码」激活（找发码人按本机机器码签发）。
# ============================================================
set -euo

PORT=${PORT:-8787}
PKG_URL=${PKG_URL:-https://github.com/yingzi-max/artex-enhanced/releases/download/v0.4.8/ARTEX-0.4.8-linux-x64.tar.gz}
APP_NAME=ARTEX-0.4.8-linux-x64
APP_DIR=/opt/$APP_NAME
CRED_FILE=/opt/artex048-creds.txt

log() { printf '\033[1;32m[install]\033[0m %s\n' "$*"; }

# ---------- 1. 下载 + 解压 ----------
if [ ! -x "$APP_DIR/artex" ]; then
  log "下载 ARTEX 0.4.8 包（约 580MB）…"
  curl -fL "$PKG_URL" -o /tmp/artex048.tar.gz
  log "解压到 /opt …"
  mkdir -p /opt
  tar -xzf /tmp/artex048.tar.gz -C /opt
  rm -f /tmp/artex048.tar.gz
fi
cd "$APP_DIR"
chmod +x *.sh artex 2>/dev/null || true
log "包就绪: $APP_DIR"

# ---------- 2. 装依赖 ----------
# install-deps.sh 结尾那步 psql '\gexec' 在部分环境会语法报错导致建库失败，先手工建库兜底
log "安装系统依赖（PostgreSQL/nmap/JDK/Python/Chromium/Node）…"
bash install-deps.sh || log "install-deps.sh 有报错，继续（下面兜底）"
if command -v psql >/dev/null 2>&1; then
  runuser -u postgres -- createdb -O postgres artex 2>/dev/null || true
fi

# ---------- 3. 对齐 config.json 里的数据库密码 ----------
if [ -f .pgpass.generated ] && [ -f config.json ]; then
  PG_PASS=$(head -1 .pgpass.generated | cut -d: -f5)
  python3 - "$PG_PASS" <<'PY' 2>/dev/null || true
import json, sys
p = sys.argv[1]
try:
    cfg = json.load(open('config.json'))
    cfg.setdefault('database', {})['password'] = p
    json.dump(cfg, open('config.json', 'w'), ensure_ascii=False, indent=2)
    print('config.json password aligned')
except Exception as e:
    print('config align skipped:', e)
PY
fi

# ---------- 4. systemd 服务 ----------
cat > /etc/systemd/system/artex048.service <<EOF
[Unit]
Description=ARTEX 0.4.8 autonomous pentest platform
After=network.target postgresql.service
[Service]
WorkingDirectory=$APP_DIR
ExecStart=/bin/bash $APP_DIR/start.sh -addr 0.0.0.0:$PORT
Restart=on-failure
RestartSec=5
[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now artex048 >/dev/null 2>&1 || true
systemctl restart artex048
for i in $(seq 1 40); do
  curl -sf -o /dev/null "http://127.0.0.1:$PORT/" && break
  sleep 1
done
log "服务已启动"

# ---------- 5. 初始化 admin 密码（仅首次） ----------
sleep 3
GATE=$(cat data/gate.path 2>/dev/null || true)
if [ -z "$GATE" ]; then
  GATE=""
  log "未读到 data/gate.path（若绑定 0.0.0.0 会自动启用门控）"
fi
ADMIN_PASS=$(head -c 24 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 16)
INIT_RESP=$(curl -sf -X POST "http://127.0.0.1:$PORT${GATE}/api/auth/init" \
  -H 'Content-Type: application/json' -d "{\"password\":\"$ADMIN_PASS\"}" 2>/dev/null || echo "")
if ! echo "$INIT_RESP" | grep -q '"token"'; then
  ADMIN_PASS="(已存在，沿用旧密码)"
fi

# ---------- 6. 拿机器码 + 可选自动激活 + 输出 ----------
TOKEN=$(echo "$INIT_RESP" | sed -n 's/.*"token":"\([^"]*\)".*/\1/p')
MACHINE=""
ACT_RESULT=""
if [ -n "$TOKEN" ]; then
  STATUS=$(curl -sf "http://127.0.0.1:$PORT${GATE}/api/license/status" -H "Authorization: Bearer $TOKEN" 2>/dev/null || true)
  MACHINE=$(echo "$STATUS" | sed -n 's/.*"machine":"\([^"]*\)".*/\1/p')
  # 如果调用方带了 ACTIVATION_CODE，自动激活（码不写死进仓库）
  if [ -n "${ACTIVATION_CODE:-}" ]; then
    ACT_RESULT=$(curl -sf -X POST "http://127.0.0.1:$PORT${GATE}/api/license/activate" \
      -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' \
      -d "{\"code\":\"$ACTIVATION_CODE\"}" 2>/dev/null || echo '{"error":"activate request failed"}')
  fi
fi
PUBLIC_IP=$(curl -sf https://api.ipify.org || echo "服务器IP")
GATE_TOKEN=$(echo "$GATE" | sed 's#.*/g-##')
cat > "$CRED_FILE" <<EOF
访问链接: http://$PUBLIC_IP:$PORT$GATE#k=$GATE_TOKEN
门控密码: $GATE_TOKEN
admin 密码: $ADMIN_PASS
机器码: $MACHINE
激活结果: ${ACT_RESULT:-未激活（未提供 ACTIVATION_CODE）}
EOF
chmod 600 "$CRED_FILE"
cat <<SUMMARY
============================================
 ✅ ARTEX 0.4.8 部署完成
============================================
 访问链接 : http://$PUBLIC_IP:$PORT$GATE#k=$GATE_TOKEN
 门控密码 : $GATE_TOKEN
 admin密码: $ADMIN_PASS
 机器码   : $MACHINE
 激活     : ${ACT_RESULT:-未激活（未提供 ACTIVATION_CODE）}
--------------------------------------------
 首次使用：
 1. 打开上面的链接（必须带 /g-xxx 门控路径）
 2. 登录后用「系统 → LLM」配模型
 3. 未激活时：UI 提示「需要激活」→ 把机器码发给发码人换授权码 → 粘贴激活
 凭证已保存: $CRED_FILE
 服务管理 : systemctl status artex048
 日志     : tail -f /opt/artex048.log
============================================
SUMMARY
