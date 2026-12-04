# ARTEX 增强版 · 部署与使用

> 基于 Hinln/ARTEX 的 L4-L8 攻击强化版（WAF 绕过矩阵 / 三档派单 / 6 Workers / 知识库注入 / 内存马 sidecar）

## 一、一键部署（全新 Ubuntu/Debian 服务器，root 下一条命令）

```bash
curl -fsSL https://raw.githubusercontent.com/yingzi-max/artex-enhanced/main/install.sh | bash
```

或手动：

```bash
git clone https://github.com/yingzi-max/artex-enhanced
cd artex-enhanced && bash install.sh
```

**完成后自动输出：**

```
 网站 : http://<服务器IP>:8787
 账号 : ARTEX
 密码 : <随机生成，只显示一次>
```

凭证同时保存在服务器 `/opt/artex2/credentials.txt`。
忘记密码：服务器上执行 `curl -X POST http://127.0.0.1:8787/api/auth/change-password`（需旧密码），
或删 `/opt/artex2/data` 与 PG 数据卷后重启重新初始化（会清空数据）。

## 二、首次使用（5 分钟上手）

1. **配模型渠道**：登录 → 左侧「系统 → LLM」→ 右上「新建」
   - 名称随意（如 mhenwa）
   - 格式选 **OpenAI (Chat Completions)**
   - 模型填 `deepseek-v4.1-flash`（或你自己的模型名）
   - Base URL 填 `https://api.mhenwa.cc/v1`（或你的渠道）
   - API Key 填你的 key → 保存 → 卡片上「设为激活」
2. **开打**：左侧「功能 → 任务」→ 右上「新建任务」
   - 描述：测试对象（授权目标 URL）
   - 目标：要达成什么（如「完成侦察→漏洞验证→带证据报告」）
   - 创建后**全自动**：planner 自动规划 → 6 个 Worker 并发执行 → 漏洞自动上报 → 报告自动生成
3. **看结果**：左侧「发现」看漏洞列表（严重度/证据/复测按钮）；任务页看进度与 Token 消耗

## 三、增强版特有功能

| 功能 | 在哪用 |
|---|---|
| **WAF 自动识别+绕过** | 全自动：被拦时自动判厂商（CF/Akamai/阿里/腾讯/安全狗/360…）并把绕过矩阵回灌下一轮（TLS 指纹/双编码/分块/参数污染…） |
| **三档战术派单** | 全自动：档1打穿（有漏洞直推影响面）→ 档2打通（确认可疑面）→ 档3打面（侦察）；深度优先于覆盖度 |
| **指挥思路（Doctrine）** | 系统 → 系统配置 可选：rce-first / attack-web / recon / post-exploit |
| **知识库** | 内置：武器 40803 条 / Payload 6693 / Nuclei 11096 / MSF 5057，planner 自动路由 |
| **拦截态势** | 任务详情 graph 里看 waf 字段（blocked_total/hard_banned） |
| **内存马 sidecar** | 服务器上 `scripts/sidecar.sh up` 起 Java Chains(:8011) + MemShellParty(:18080)，worker 用 Bash 调 |

## 四、运维命令

```bash
systemctl status artex        # 状态
journalctl -u artex -f        # 实时日志
systemctl restart artex       # 重启
cat /opt/artex2/credentials.txt   # 看凭证
```

## 五、注意

- 本工具为攻击性安全评估平台，**仅用于授权测试**（自有资产/书面授权/公开靶场）。
- 大库（CVE×CPE 309 万条）可选：把 kb/big 放到服务器 `/opt/artex2/assets/kb/big` 后重启。
- 换服务器 = 新服务器跑一遍「一键部署」即可，数据不迁移。
