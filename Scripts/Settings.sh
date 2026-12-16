#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (C) 2026 VIKINGYFY

#移除luci-app-attendedsysupgrade
find ./feeds/luci/collections/ -type f -name "Makefile" -exec sed -i "/attendedsysupgrade/d" {} +
#修改默认主题
find ./feeds/luci/collections/ -type f -name "Makefile" -exec sed -i "s/luci-theme-bootstrap/luci-theme-$WRT_THEME/g" {} +
#修改immortalwrt.lan关联IP
find ./feeds/luci/modules/luci-mod-system/ -type f -name "flash.js" -exec sed -i "s/192\.168\.[0-9]*\.[0-9]*/$WRT_IP/g" {} +
#添加编译日期标识
find ./feeds/luci/modules/luci-mod-status/ -type f -name "10_system.js" -exec sed -i "s/(\(luciversion || ''\))/(\1) + (' \/ $WRT_MARK-$WRT_DATE')/g" {} +

#修改默认WIFI账号密码
WIFI_UC="./package/network/config/wifi-scripts/files/lib/wifi/mac80211.uc"
ROUTER_TOOL="./package/emortal/luci-app-router-tool/root/etc/config/router-tool"
for file in "$ROUTER_TOOL" "$WIFI_UC"; do
	[ -f "$file" ] && sed -i "s/ssid '.*'/ssid '$WRT_SSID'/g; s/key '.*'/key '$WRT_WORD'/g" "$file"
done

CFG_FILE="./package/base-files/files/bin/config_generate"
#修改默认IP地址
sed -i "s/192\.168\.[0-9]*\.[0-9]*/$WRT_IP/g" $CFG_FILE
#修改默认主机名
sed -i "s/hostname='.*'/hostname='$WRT_NAME'/g" $CFG_FILE

#配置文件修改
echo "CONFIG_PACKAGE_luci=y" >> ./.config
echo "CONFIG_LUCI_LANG_zh_Hans=y" >> ./.config
echo "CONFIG_PACKAGE_luci-theme-$WRT_THEME=y" >> ./.config
echo "CONFIG_PACKAGE_luci-app-$WRT_THEME=y" >> ./.config
echo "CONFIG_PACKAGE_luci-app-$WRT_THEME-config=y" >> ./.config

#axonhub 的 go.mod 要求 go >= 1.27.5，而 feeds 里的 golang 还是 1.27.4（GOTOOLCHAIN=local），
#编译必挂：go: ../../go.mod requires go >= 1.27.5。该插件非必需，先关掉入口包，
#axonhub 只是它的依赖，一起关；等 feeds 的 Go 版本跟上后可删掉这段
sed -i '/^CONFIG_PACKAGE_luci-app-axonhub=y$/d; /^CONFIG_PACKAGE_axonhub=y$/d' ./.config
echo "# CONFIG_PACKAGE_luci-app-axonhub is not set" >> ./.config
echo "# CONFIG_PACKAGE_axonhub is not set" >> ./.config

#引入私有扩展配置
if [ -f "$GITHUB_WORKSPACE/Config/PRIVATE.txt" ]; then
	echo "Applying private configurations from PRIVATE.txt..."
	cat $GITHUB_WORKSPACE/Config/PRIVATE.txt >> ./.config
fi

#手动调整的插件
if [ -n "$WRT_PACKAGE" ]; then
	echo -e "$WRT_PACKAGE" >> ./.config
fi

#高通平台调整
DTS_PATH="./target/linux/qualcommax/dts/"
if [[ "${WRT_TARGET^^}" == *"QUALCOMMAX"* ]]; then
	#无WIFI配置调整Q6大小
	if [[ "$WRT_WIFI" == "WIFI-NO" ]]; then
		find $DTS_PATH -type f ! -iname '*nowifi*' -exec sed -i 's/ipq\(6018\|8074\).dtsi/ipq\1-nowifi.dtsi/g' {} +
		echo "qualcommax set up nowifi successfully!"
	fi
fi

#软件源：选用 opkg 包管理时固定为下列镜像源；切到 apk 包管理时不生成该覆盖文件，沿用默认源
if grep -q '^CONFIG_PACKAGE_opkg=y$' ./.config && ! grep -q '^CONFIG_USE_APK=y$' ./.config; then
	mkdir -p ./files/etc/opkg
	cat > ./files/etc/opkg/distfeeds.conf <<'EOF'
src/gz openwrt_base https://mirrors.vsean.net/openwrt/releases/24.10-SNAPSHOT/packages/aarch64_cortex-a53/base/
src/gz openwrt_luci https://mirrors.vsean.net/openwrt/releases/24.10-SNAPSHOT/packages/aarch64_cortex-a53/luci/
src/gz openwrt_packages https://mirrors.vsean.net/openwrt/releases/24.10-SNAPSHOT/packages/aarch64_cortex-a53/packages/
src/gz openwrt_routing https://mirrors.vsean.net/openwrt/releases/24.10-SNAPSHOT/packages/aarch64_cortex-a53/routing/
src/gz openwrt_telephony https://mirrors.vsean.net/openwrt/releases/24.10-SNAPSHOT/packages/aarch64_cortex-a53/telephony/
EOF
	echo "opkg 软件源已固定为 mirrors.vsean.net (24.10-SNAPSHOT/aarch64_cortex-a53)"

	#禁用 opkg 签名校验：源码树里若存在 opkg.conf 模板直接改，另外加一次首启兜底，
	#保证最终 /etc/opkg.conf 中的 option check_signature 变成 #option check_signature
	find ./package ./feeds -maxdepth 6 -type f -name opkg.conf 2>/dev/null | while read -r f; do
		sed -i 's/^[[:space:]]*option check_signature/#option check_signature/' "$f"
	done
	mkdir -p ./files/etc/uci-defaults
	cat > ./files/etc/uci-defaults/99-opkg-no-check-signature <<'EOF'
#!/bin/sh
[ -f /etc/opkg.conf ] && sed -i 's/^[[:space:]]*option check_signature/#option check_signature/' /etc/opkg.conf
exit 0
EOF
	chmod 755 ./files/etc/uci-defaults/99-opkg-no-check-signature
	echo "opkg 签名校验已禁用（option check_signature -> #option check_signature）"
else
	rm -f ./files/etc/opkg/distfeeds.conf ./files/etc/uci-defaults/99-opkg-no-check-signature
	echo "apk 包管理：沿用默认软件源"
fi
