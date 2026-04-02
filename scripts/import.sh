#!/bin/bash
# OpenClaw 配置导入脚本
# 用途：在新环境恢复 OpenClaw 配置

set -e

# 支持多个可能的备份文件位置
BACKUP_FILE="${1:-$HOME/openclaw-backup.tar.gz}"
OPENCLAW_DIR="$HOME/.openclaw"

# 如果指定路径不存在，尝试其他常见位置
if [ ! -f "$BACKUP_FILE" ]; then
    if [ -f "/tmp/openclaw-backup.tar.gz" ]; then
        BACKUP_FILE="/tmp/openclaw-backup.tar.gz"
    elif [ -f "$HOME/.openclaw/openclaw-backup.tar.gz" ]; then
        BACKUP_FILE="$HOME/.openclaw/openclaw-backup.tar.gz"
    fi
fi

echo "🔧 OpenClaw 配置导入脚本"
echo "========================"

# 检查备份文件是否存在
if [ ! -f "$BACKUP_FILE" ]; then
    echo "❌ 错误：未找到备份文件"
    echo "   请在以下位置之一放置备份文件："
    echo "   - $HOME/openclaw-backup.tar.gz"
    echo "   - /tmp/openclaw-backup.tar.gz"
    echo "   - 或作为参数传递：bash import.sh /path/to/backup.tar.gz"
    exit 1
fi

echo "📦 使用备份文件：$BACKUP_FILE"

# 确认操作
echo ""
echo "⚠️  警告：此操作将覆盖当前 OpenClaw 配置"
echo "   当前配置目录：$OPENCLAW_DIR"
read -p "是否继续？(y/N): " confirm
if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
    echo "❌ 已取消"
    exit 0
fi

# 停止 OpenClaw 服务
echo ""
echo "🛑 停止 OpenClaw 服务..."
openclaw gateway stop 2>/dev/null || echo "  (服务可能未运行)"

# 备份当前配置
echo ""
echo "💾 备份当前配置..."
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_OLD="$OPENCLAW_DIR.backup.$TIMESTAMP"
if [ -d "$OPENCLAW_DIR" ]; then
    mv "$OPENCLAW_DIR" "$BACKUP_OLD"
    echo "  ✓ 旧配置已备份到：$BACKUP_OLD"
else
    echo "  ℹ  旧配置目录不存在，跳过备份"
fi

# 创建新目录
mkdir -p "$OPENCLAW_DIR"

# 解压备份
echo ""
echo "📦 解压备份文件..."
cd /tmp || cd "$HOME"
tar -xzvf "$BACKUP_FILE"

# 导入配置
echo ""
echo "📋 导入配置..."
if [ -d "openclaw-backup" ]; then
    cp -r openclaw-backup/* "$OPENCLAW_DIR/"
    echo "  ✓ 配置已导入"
else
    echo "❌ 错误：备份文件结构异常"
    exit 1
fi

# 清理临时文件
rm -rf /tmp/openclaw-backup

# 检查权限
echo ""
echo "🔐 设置权限..."
chmod 700 "$OPENCLAW_DIR"
chmod 600 "$OPENCLAW_DIR/openclaw.json" 2>/dev/null || true
find "$OPENCLAW_DIR/credentials" -type f -exec chmod 600 {} \; 2>/dev/null || true

# 重启服务
echo ""
echo "🚀 重启 OpenClaw 服务..."
openclaw gateway restart

echo ""
echo "✅ 迁移完成！"
echo ""
echo "📋 后续检查："
echo "   1. 运行 openclaw status 检查服务状态"
echo "   2. 检查飞书/微信通道是否需要重新绑定"
echo "   3. 检查设备配对是否需要重新扫码"
echo "   4. 验证 API 密钥是否有效"
echo ""
echo "🔧 如需恢复旧配置："
echo "   openclaw gateway stop"
echo "   rm -rf $OPENCLAW_DIR"
echo "   mv $BACKUP_OLD $OPENCLAW_DIR"
echo "   openclaw gateway start"
echo ""
