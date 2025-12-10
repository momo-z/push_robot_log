#!/bin/bash

# 1. 检查是否为 Wifi 连接
# 获取默认网关的接口名称 (通常 Android/Linux 下 Wifi 接口名为 wlan0 或 wlp...)
current_iface=$(ip route | grep default | awk '{print $5}' | head -n 1)

# 判断接口名是否包含 "wlan" (适用于大多数 Wifi 接口命名)
if [[ "$current_iface" == *"wlan"* ]]; then
    echo "✅ 检测到 Wifi 连接 ($current_iface)，准备执行任务..."
else
    echo "⚠️  非 Wifi 连接 (当前接口: $current_iface)。任务终止。"
    exit 1
fi

# 定义查找条件和目标文件
SEARCH_PATTERN="NavigationService.g3log*"
SIZE_LIMIT="+22M"
TARGET_DIR="/tmp"
ARCHIVE_NAME="logs_backup.tar"

# 查找符合条件的文件列表
file_list=$(find . -maxdepth 1 -name "$SEARCH_PATTERN" -size "$SIZE_LIMIT")

# 检查是否找到文件
if [ -z "$file_list" ]; then
    echo "没有发现大于 22M 的日志文件。"
    exit 0
fi

# 2. 统计数量和总大小 (不显示单个文件大小)
count=$(echo "$file_list" | wc -l)
echo "--------------------------------"
echo "发现符合条件的文件数量: $count 个"
# 使用 du -ch 统计并只取最后一行(总用量)
total_size=$(echo "$file_list" | xargs du -ch | tail -n 1 | awk '{print $1}')
echo "文件总大小: $total_size"
echo "--------------------------------"

# 3. 打包文件到 tmp 目录
echo "正在打包..."
# 使用 xargs 将文件列表传递给 tar
# echo "$file_list" | xargs tar -cf "$TARGET_DIR/$ARCHIVE_NAME"

# if [ $? -eq 0 ]; then
#     echo "🎉 打包成功: $TARGET_DIR/$ARCHIVE_NAME"
# else
#     echo "❌ 打包失败"
# fi