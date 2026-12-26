#!/bin/bash
# diy-part2.sh - 在更新 feeds 之后执行的自定义脚本

# 创建 uci-defaults 目录（如果不存在）
mkdir -p package/base-files/files/etc/uci-defaults/

# 写入 WiFi 自定义初始化脚本
cat << 'EOF' > package/base-files/files/etc/uci-defaults/99-custom-wifi
#!/bin/sh

# 统一设置密码和加密方式（请根据需要修改密码）
WIFI_PASSWORD="12345678"

# 自动遍历无线射频设备
for rad in 0 1; do
    # 获取当前 radio 的实际频段 (2g 或 5g)
    band=$(uci get wireless.radio${rad}.band 2>/dev/null)
    
    if [ "$band" = "2g" ]; then
        # 匹配到 2.4G 频段
        uci set wireless.radio${rad}.disabled='0'
        uci set wireless.default_radio${rad}.ssid='OpenWrt-2.4G'
    elif [ "$band" = "5g" ]; then
        # 匹配到 5G 频段
        uci set wireless.radio${rad}.disabled='0'
        uci set wireless.default_radio${rad}.ssid='OpenWrt-5G'
    fi
    
    # 统一应用加密方式和密码
    uci set wireless.default_radio${rad}.encryption='psk2'
    uci set wireless.default_radio${rad}.key="$WIFI_PASSWORD"
    uci set wireless.default_radio${rad}.disabled='0'
done

# 提交更改
uci commit wireless

exit 0
EOF

# 赋予脚本执行权限
chmod +x package/base-files/files/etc/uci-defaults/99-custom-wifi
