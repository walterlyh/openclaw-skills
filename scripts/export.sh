#!/bin/bash
# OpenClaw 配置导出脚本
# 用途：完整备份 OpenClaw 配置用于迁移
# 特性：自动检测环境并复制备份到本地可访问位置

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

# 检测运行环境
detect_environment() {
    # 检测 Termux (Android)
    if [ -n "$TERMUX_VERSION" ] || [ -d "/data/data/com.termux" ] || command -v termux-setup-storage &>/dev/null; then
        echo "termux"
        return
    fi
    
    # 检测是否为远程 SSH 会话
    if [ -n "$SSH_CONNECTION" ] || [ -n "$SSH_CLIENT" ]; then
        echo "ssh_remote"
        return
    fi
    
    # 检测是否为 WSL
    if grep -qi microsoft /proc/version 2>/dev/null; then
        echo "wsl"
        return
    fi
    
    # 默认本地
    echo "local"
}

ENV_TYPE=$(detect_environment)
echo "🖥️  检测环境：$ENV_TYPE"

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

# 根据环境复制备份到本地可访问位置
copy_to_local() {
    local src_file="$1"
    local dest_dir=""
    local dest_file=""
    
    case "$ENV_TYPE" in
        termux)
            # Termux: 复制到 Android 公共 Download 目录
            if [ -d "$HOME/storage/downloads" ]; then
                dest_dir="$HOME/storage/downloads"
                dest_file="$dest_dir/openclaw-backup.tar.gz"
                echo ""
                echo "📱 Termux 环境：复制到 Android Download 目录..."
                cp "$src_file" "$dest_file"
                if [ $? -eq 0 ]; then
                    echo "  ✓ 已复制到：$dest_file"
                    echo "  📂 可在文件管理器的「下载」目录中找到"
                else
                    echo "  ⚠ 复制失败，请手动授权存储权限"
                    echo "    运行：termux-setup-storage"
                fi
            else
                echo ""
                echo "⚠️  未找到 storage/downloads 目录"
                echo "   请运行：termux-setup-storage 授权存储访问"
            fi
            ;;
        
        ssh_remote)
            # 远程 SSH: 提示用户 scp 下载
            echo ""
            echo "🖥️  远程服务器环境：请在本地电脑执行以下命令下载备份"
            echo "   scp $USER@$(hostname):$BACKUP_FILE ~/Downloads/"
            echo ""
            echo "   或使用 SFTP 客户端连接到 $(hostname) 下载"
            ;;
        
        wsl)
            # WSL: 复制到 Windows 可访问位置
            dest_dir="/mnt/c/Users/$USER/Downloads"
            if [ -d "$dest_dir" ]; then
                dest_file="$dest_dir/openclaw-backup.tar.gz"
                echo ""
                echo "🐧 WSL 环境：复制到 Windows Download 目录..."
                cp "$src_file" "$dest_file"
                if [ $? -eq 0 ]; then
                    echo "  ✓ 已复制到：$dest_file"
                    echo "  📂 可在 Windows 文件管理器的「下载」目录中找到"
                else
                    echo "  ⚠ 复制失败，检查 Windows 路径是否可访问"
                fi
            else
                echo ""
                echo "⚠️  未找到 Windows Download 目录"
                echo "   备份文件仍在：$BACKUP_FILE"
            fi
            ;;
        
        local)
            # 本地环境：无需额外复制
            echo ""
            echo "💻 本地环境：备份文件已在 $BACKUP_FILE"
            ;;
    esac
}

# 执行复制
copy_to_local "$BACKUP_FILE"

echo ""
echo "📤 下一步："
echo "   1. 将备份文件传输到新机器"
echo "      scp $BACKUP_FILE user@new-machine:~/"
echo "   2. 在新机器上运行导入脚本"
echo "      bash ~/.openclaw/workspace/skills/openclaw-migrate/scripts/import.sh"
echo ""
