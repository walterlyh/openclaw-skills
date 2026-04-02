#!/bin/bash
# OpenClaw 配置导出脚本
# 用途：完整备份 OpenClaw 配置用于迁移

set -e

OPENCLAW_DIR="$HOME/.openclaw"
OUTPUT_DIR="${1:-$HOME}"
BACKUP_NAME="openclaw-backup"
BACKUP_DIR="$OUTPUT_DIR/$BACKUP_NAME"

echo "🔍 OpenClaw 配置导出脚本"
echo "========================"

# 检查 openclaw 目录是否存在
if [ ! -d "$OPENCLAW_DIR" ]; then
    echo "❌ 错误：未找到 OpenClaw 目录 $OPENCLAW_DIR"
    exit 1
fi

# 创建备份目录
echo "📁 创建备份目录：$BACKUP_DIR"
rm -rf "$BACKUP_DIR"
mkdir -p "$BACKUP_DIR"

# 导出配置文件
echo "📋 导出配置文件..."
if [ -f "$OPENCLAW_DIR/openclaw.json" ]; then
    cp "$OPENCLAW_DIR/openclaw.json" "$BACKUP_DIR/"
    echo "  ✓ openclaw.json"
else
    echo "  ⚠ openclaw.json 不存在"
fi

# 导出工作区
if [ -d "$OPENCLAW_DIR/workspace" ]; then
    cp -r "$OPENCLAW_DIR/workspace" "$BACKUP_DIR/"
    echo "  ✓ workspace/"
else
    echo "  ⚠ workspace/ 不存在"
fi

# 导出记忆
if [ -d "$OPENCLAW_DIR/memory" ]; then
    cp -r "$OPENCLAW_DIR/memory" "$BACKUP_DIR/"
    echo "  ✓ memory/"
else
    echo "  ⚠ memory/ 不存在"
fi

# 导出自定义技能
if [ -d "$OPENCLAW_DIR/skills" ]; then
    cp -r "$OPENCLAW_DIR/skills" "$BACKUP_DIR/"
    echo "  ✓ skills/"
else
    echo "  ⚠ skills/ 不存在"
fi

# 导出凭证（敏感数据，谨慎处理）
if [ -d "$OPENCLAW_DIR/credentials" ]; then
    cp -r "$OPENCLAW_DIR/credentials" "$BACKUP_DIR/"
    echo "  ✓ credentials/ ⚠️  包含敏感数据"
else
    echo "  ⚠ credentials/ 不存在"
fi

# 导出设备配对信息
if [ -d "$OPENCLAW_DIR/devices" ]; then
    cp -r "$OPENCLAW_DIR/devices" "$BACKUP_DIR/"
    echo "  ✓ devices/"
else
    echo "  ⚠ devices/ 不存在"
fi

# 打包
echo "📦 打包备份..."
cd "$OUTPUT_DIR"
tar -czvf "$BACKUP_NAME.tar.gz" "$BACKUP_NAME/"

# 清理临时目录
rm -rf "$BACKUP_DIR"

# 显示结果
BACKUP_FILE="$OUTPUT_DIR/$BACKUP_NAME.tar.gz"
BACKUP_SIZE=$(du -h "$BACKUP_FILE" | cut -f1)

echo ""
echo "✅ 导出完成！"
echo "   备份文件：$BACKUP_FILE"
echo "   大小：$BACKUP_SIZE"
echo ""
echo "📤 下一步："
echo "   1. 将备份文件传输到新机器"
echo "      scp $BACKUP_FILE user@new-machine:~/"
echo "   2. 在新机器上运行导入脚本"
echo "      bash ~/.openclaw/workspace/skills/openclaw-migrate/scripts/import.sh"
echo ""
