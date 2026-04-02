# OpenClaw 配置迁移工具

## 快速开始

### 3 步完成迁移

```bash
# 1. 在源机器导出
bash ~/.openclaw/workspace/skills/openclaw-migrate/scripts/export.sh

# 2. 传输到新机器
scp ~/openclaw-backup.tar.gz user@new-machine:~/

# 3. 在新机器导入
bash ~/.openclaw/workspace/skills/openclaw-migrate/scripts/import.sh
```

## 详细文档

### 导出脚本 (export.sh)

**功能**: 完整备份 OpenClaw 配置，自动检测环境并复制到本地可访问位置

**用法**:
```bash
# 基本用法
bash scripts/export.sh

# 指定输出目录
bash scripts/export.sh /path/to/output/dir
```

**输出**:
- `~/openclaw-backup.tar.gz` - 备份压缩包
- 终端显示备份大小和内容清单
- 自动复制到本地可访问位置（根据环境）

**环境检测与自动复制**:

| 环境 | 检测方式 | 自动复制目标 |
|------|----------|--------------|
| **Termux (Android)** | `$TERMUX_VERSION` 或 `/data/data/com.termux` | `~/storage/downloads/` (Android 下载目录) |
| **远程 SSH** | `$SSH_CONNECTION` 或 `$SSH_CLIENT` | 显示 scp 下载命令 |
| **WSL** | `/proc/version` 包含 "microsoft" | `/mnt/c/Users/$USER/Downloads/` |
| **本地 Linux/macOS** | 其他情况 | 无需复制，备份在原位 |

**备份内容**:
```
openclaw-backup/
├── openclaw.json          # 主配置
├── workspace/             # 工作区
│   ├── SOUL.md
│   ├── USER.md
│   ├── IDENTITY.md
│   ├── AGENTS.md
│   └── skills/
├── memory/                # 记忆
│   └── main.sqlite
├── credentials/           # 凭证 ⚠️
└── devices/               # 设备配对
```

---

### 导入脚本 (import.sh)

**功能**: 在新环境恢复 OpenClaw 配置

**用法**:
```bash
# 自动检测备份文件（~/ 或 /tmp/）
bash scripts/import.sh

# 指定备份文件路径
bash scripts/import.sh /path/to/openclaw-backup.tar.gz
```

**执行流程**:
1. 检查备份文件是否存在
2. 停止 OpenClaw 服务
3. 备份当前配置（`~/.openclaw.backup.时间戳`）
4. 解压并导入新配置
5. 设置文件权限
6. 重启 OpenClaw 服务

**回滚方法**:
```bash
# 停止服务
openclaw gateway stop

# 恢复旧配置
rm -rf ~/.openclaw
mv ~/.openclaw.backup.20260402_093000 ~/.openclaw

# 重启服务
openclaw gateway start
```

---

## 高级用法

### 选择性备份

如果只想备份部分内容，可以手动操作：

```bash
# 只备份工作区
cp -r ~/.openclaw/workspace ~/workspace-backup

# 只备份配置
cp ~/.openclaw/openclaw.json ~/config-backup.json

# 只备份记忆
cp -r ~/.openclaw/memory ~/memory-backup
```

### 跨平台迁移

#### Linux/macOS → Windows (WSL)
```bash
# 在 WSL 中执行相同命令
# 注意路径格式：/home/user/ 而不是 C:\Users\
```

#### 不同用户目录
如果新旧机器用户名不同，导入后检查：
```bash
# 编辑 openclaw.json，调整路径配置
nano ~/.openclaw/openclaw.json
# 查找 "workspace" 字段并更新路径
```

---

## 安全建议

### 传输安全
```bash
# ✅ 推荐：使用加密通道
scp ~/openclaw-backup.tar.gz user@host:~/
rsync -av -e ssh ~/openclaw-backup.tar.gz user@host:~/

# ❌ 避免：明文传输
# 不要通过未加密的 HTTP/FTP 传输
```

### 存储安全
```bash
# 加密备份文件（可选）
gpg -c ~/openclaw-backup.tar.gz
# 输入密码后生成 openclaw-backup.tar.gz.gpg

# 解密
gpg ~/openclaw-backup.tar.gz.gpg
```

### 清理临时文件
```bash
# 导入完成后清理
rm -rf /tmp/openclaw-backup*
rm -rf ~/openclaw-backup.tar.gz
```

---

## 常见问题

### Q: 导入后飞书通道无法使用？
**A**: 检查 `openclaw.json` 中的 `channels.feishu.accounts` 配置，确保 appId 和 appSecret 有效。可能需要重新在飞书开放平台创建应用。

### Q: 设备配对失效？
**A**: 设备配对信息与硬件相关，迁移后需要重新扫码配对。运行 `openclaw devices` 查看配对状态。

### Q: 自定义技能丢失？
**A**: 确保备份包含 `workspace/skills/` 目录。导入后运行 `openclaw skills list` 检查。

### Q: 记忆数据库损坏？
**A**: 如果 `memory/main.sqlite` 导入后无法使用，可以尝试只迁移配置文件，记忆会重新建立。

### Q: 如何验证迁移成功？
```bash
# 检查服务状态
openclaw status

# 查看配置
openclaw gateway config

# 测试通道
# 发送一条测试消息到飞书/微信
```

---

## 技术细节

### 备份格式
- **压缩格式**: tar.gz
- **编码**: UTF-8
- **权限**: 保留原始权限（700/600）

### 脚本依赖
- bash (4.0+)
- tar
- gzip
- chmod
- openclaw CLI

### 文件大小参考
| 组件 | 典型大小 |
|------|----------|
| openclaw.json | 5-10 KB |
| workspace/ | 100-500 KB |
| memory/ | 50-200 KB |
| skills/ | 1-10 MB |
| **总计** | **1-15 MB** |

---

## 更新日志

### v1.0.0 (2026-04-02)
- 初始版本
- 支持完整配置导出/导入
- 自动备份旧配置
- 支持多路径检测
- 添加回滚功能

---

## 许可证

本技能遵循 OpenClaw 技能规范，可自由使用和修改。

## 反馈

遇到问题或有改进建议，请联系：
- GitHub Issues
- OpenClaw Discord 社区
- 技能作者：CC
