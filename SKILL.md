# OpenClaw 配置迁移技能

## 描述

将 OpenClaw 配置从一个环境完整迁移到另一个环境，包括配置文件、工作区、记忆、技能和设备配对信息。

**触发条件**:
- 用户提到 "迁移 OpenClaw 配置"
- 用户提到 "把配置移植到另一台机器"
- 用户提到 "备份/恢复 OpenClaw"
- 用户提到 "克隆 OpenClaw 实例"
- 用户提到 "配置同步" 或 "环境迁移"

## 核心能力

1. **完整备份**: 导出所有配置、工作区、记忆和凭证
2. **安全传输**: 生成可传输的备份包
3. **一键恢复**: 在新环境快速导入配置
4. **回滚支持**: 自动备份旧配置以便恢复

## 使用流程

### 步骤 1: 在源机器导出

```bash
# 运行导出脚本（自动检测环境）
bash ~/.openclaw/workspace/skills/openclaw-migrate/scripts/export.sh

# 输出：~/openclaw-backup.tar.gz
# 自动复制：
# - Termux: → Android Download 目录
# - SSH 远程: 显示 scp 下载命令
# - WSL: → Windows Download 目录
# - 本地: 无需复制
```

### 步骤 2: 传输到新机器

```bash
# 方式 A: scp
scp ~/openclaw-backup.tar.gz user@new-machine:~/

# 方式 B: rsync
rsync -av ~/openclaw-backup.tar.gz user@new-machine:~/

# 方式 C: 手动拷贝（U 盘/网盘）
```

### 步骤 3: 在新机器导入

```bash
# 运行导入脚本（自动检测备份文件）
bash ~/.openclaw/workspace/skills/openclaw-migrate/scripts/import.sh

# 或指定路径
bash ~/.openclaw/workspace/skills/openclaw-migrate/scripts/import.sh /path/to/backup.tar.gz
```

## 备份内容

| 目录/文件 | 说明 | 敏感性 |
|-----------|------|--------|
| `openclaw.json` | 主配置（模型、通道、插件） | 中（含 API 配置） |
| `workspace/` | 工作区文件（SOUL.md, USER.md 等） | 低 |
| `memory/` | 记忆数据库 | 中 |
| `skills/` | 自定义技能 | 低 |
| `credentials/` | 凭证存储 | **高** |
| `devices/` | 设备配对信息 | 中 |

## 注意事项

### 安全
- ⚠️ 备份包含敏感凭证，请安全传输和存储
- ⚠️ 传输后及时清理临时文件
- ⚠️ 建议使用加密通道（scp/rsync over SSH）

### 兼容性
- ✅ 支持跨平台迁移（Linux/macOS/Windows WSL）
- ⚠️ 路径差异需手动调整（如工作区路径）
- ⚠️ 通道绑定可能需要重新验证（飞书/微信/Telegram）

### 恢复
- ✅ 导入前自动备份旧配置到 `~/.openclaw.backup.时间戳`
- ✅ 支持回滚到旧配置

## 故障排查

| 问题 | 解决方案 |
|------|----------|
| 导入脚本报 "未找到备份文件" | 确认备份文件在 `~/` 或 `/tmp/` 目录 |
| 飞书通道失效 | 重新在飞书开放平台验证 appId/secret |
| 设备配对失效 | 重新扫码配对设备 |
| 权限错误 | 运行 `chmod +x scripts/*.sh` |

## 相关文件

- `scripts/export.sh` - 导出脚本
- `scripts/import.sh` - 导入脚本
- `README.md` - 详细文档

## 版本

- **版本**: 1.0.0
- **最后更新**: 2026-04-02
- **作者**: CC (基于 z-bot 配置迁移经验)
