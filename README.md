# ARTEX 0.4.8 · 部署与使用

> AI 自主渗透测试控制台（Go 后端 + Next.js 前端，含 17 个内置安全工具 + redteam 知识库）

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
 访问链接 : http://<服务器IP>:8787/g-xxxx#k=xxxx   ← 必须带门控路径
 门控密码 : <路径里的 token>
 admin密码: <随机生成>
 机器码   : <本机机器码>
```

凭证保存在服务器 `/opt/artex048-creds.txt`（600 权限）。

## 二、首次使用

1. **打开链接**：必须用「带 `/g-xxxx` 门控路径 + `#k=` 尾部密码」的完整链接（直接访问 8787 只会看到伪装 nginx 页）。门控有防爆破，连错 5 次锁 20 秒。
2. **激活**：首次操作任务时 UI 会提示「需要激活」并显示**本机机器码**——把机器码发给发码人换授权码，粘贴激活（授权码绑定机器码+MAC+到期日，换机/重装需重新签发）。
3. **配模型**：系统 → LLM → 新建渠道（OpenAI 格式，填 Base URL + Key + 模型名）→ 设为激活。
4. **开打**：功能 → 任务 → 新建任务 → 填目标 → 全自动（规划 → 多 Agent 并发执行 → 漏洞上报 → 报告）。

## 三、内置能力

- **安全工具链**（data/tools，随包）：nuclei / katana / httpx / naabu / subfinder / dnsx / ligolo / frp / chisel / suo5 / ffuf / fscan / gogo / gospider / ksubdomain / penelope
- **redteam 知识库**（741MB）+ nuclei-templates（14,365 个模板）+ skills（17,154 个）
- **功能模块**：仪表盘 / 会话 / 任务 / 探测 / 发现 / 流量录制 / 资产覆盖图 / 拦截审批 / 报告 / 资产同步（ScopeSentry）
- **授权**：机器码激活（licensing：设备+MAC+到期日）

## 四、运维命令

```bash
systemctl status artex048      # 状态
tail -f /opt/artex048.log      # 实时日志
systemctl restart artex048     # 重启
cat /opt/artex048-creds.txt    # 凭证
```

## 五、注意

- 本工具为攻击性安全评估平台，**仅用于授权测试**（自有资产/书面授权/公开靶场）。
- 磁盘：完整包解压约 1.9GB，跑大任务前保证服务器有 ≥2GB 空闲（nuclei 全量/大工作区会写盘）。
- 换服务器 = 新服务器跑一遍「一键部署」→ 用新机器码重新换授权码；数据不迁移。
