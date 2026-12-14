#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (C) 2026 VIKINGYFY

#安装和更新软件包
UPDATE_PACKAGE() {
	local PKG_NAME=$1
	local PKG_REPO=$2
	local PKG_BRANCH=$3
	local PKG_SPECIAL=$4
	local PKG_LIST=("$PKG_NAME" $5)  # 第5个参数为自定义名称列表
	local REPO_NAME=${PKG_REPO#*/}
	local REPO_PATH="./package/$REPO_NAME"

	echo " "

	# 删除本地可能存在的不同名称的软件包
	for NAME in "${PKG_LIST[@]}"; do
		# 查找匹配的目录
		echo "Search directory: $NAME"
		local FOUND_DIRS=$(find ./feeds/luci/ ./feeds/packages/ -maxdepth 3 -type d -iname "*$NAME*" 2>/dev/null)

		# 删除找到的目录
		if [ -n "$FOUND_DIRS" ]; then
			while read -r DIR; do
				rm -rf "$DIR"
				echo "Delete directory: $DIR"
			done <<< "$FOUND_DIRS"
		else
			echo "Not fonud directory: $NAME"
		fi
	done

	# 克隆 GitHub 仓库
	git clone --depth=1 --single-branch --branch $PKG_BRANCH "https://github.com/$PKG_REPO.git" $REPO_PATH

	# 处理克隆的仓库
	if [[ "$PKG_SPECIAL" == "pkg" ]]; then
		find $REPO_PATH/*/ -maxdepth 3 -type d -iname "*$PKG_NAME*" -prune -exec cp -rf {} ./package \;
		rm -rf $REPO_PATH
	fi
}

# 调用示例
# UPDATE_PACKAGE "OpenAppFilter" "destan19/OpenAppFilter" "master" "" "custom_name1 custom_name2"
# UPDATE_PACKAGE "open-app-filter" "destan19/OpenAppFilter" "master" "" "luci-app-appfilter oaf" 这样会把原有的open-app-filter，luci-app-appfilter，oaf相关组件删除，不会出现coremark错误。

#把包目录里的文本文件从 CRLF 转成 LF
#国内不少仓库在 Windows 下提交，Makefile 带 \r 会让 PKG_VERSION 变成 "v0.5.26\r"、
#LUCI_DEPENDS 末项变成 "+ttyd\r"，init.d/postinst 的 shebang 变成 "#!/bin/sh\r" 而无法执行。
#只处理明确的文本文件，png/jpg/字体等二进制保持原样。
FIX_CRLF() {
	local DIR="$1"
	[ -d "$DIR" ] || return 0
	find "$DIR" -type f \
		\( -name 'Makefile' -o -name '*.mk' -o -name '*.lua' -o -name '*.uc' \
		-o -name '*.htm' -o -name '*.html' -o -name '*.js' -o -name '*.css' -o -name '*.svg' \
		-o -name '*.json' -o -name '*.po' -o -name '*.pot' -o -name '*.sh' -o -name '*.md' \
		-o -name '*.lst' -o -name '*.conf' -o -name '*.init' -o -name '*.service' \
		-o -name 'postinst' -o -name 'prerm' -o -name 'dockerman' -o -name 'dockerd' \) \
		-exec sed -i 's/\r$//' {} +
}

# UPDATE_PACKAGE "包名" "项目地址" "项目分支" "pkg，可选，从大杂烩中单独提取包名插件"
UPDATE_PACKAGE "argon" "sbwml/luci-theme-argon" "openwrt-25.12"
UPDATE_PACKAGE "aurora" "eamonxg/luci-theme-aurora" "master"
UPDATE_PACKAGE "aurora-config" "eamonxg/luci-app-aurora-config" "master"
UPDATE_PACKAGE "fluent" "LazuliKao/luci-theme-fluent" "main"
UPDATE_PACKAGE "footstrap" "VizzleTF/luci-theme-footstrap" "main"
UPDATE_PACKAGE "kucat" "sirpdboy/luci-theme-kucat" "master"
UPDATE_PACKAGE "kucat-config" "sirpdboy/luci-app-kucat-config" "master"
UPDATE_PACKAGE "shadcn" "eamonxg/luci-theme-shadcn" "main"
UPDATE_PACKAGE "vantage" "anothaDev/luci-theme-vantage" "main"

UPDATE_PACKAGE "momo" "nikkinikki-org/OpenWrt-momo" "main"
UPDATE_PACKAGE "nikki" "nikkinikki-org/OpenWrt-nikki" "main"
UPDATE_PACKAGE "openclash" "vernesong/OpenClash" "dev" "pkg"
UPDATE_PACKAGE "passwall" "Openwrt-Passwall/openwrt-passwall" "main" "pkg"
UPDATE_PACKAGE "passwall2" "Openwrt-Passwall/openwrt-passwall2" "main" "pkg"

UPDATE_PACKAGE "diskmanager" "4IceG/luci-app-mini-diskmanager" "main"
UPDATE_PACKAGE "easytier" "EasyTier/luci-app-easytier" "main"
UPDATE_PACKAGE "qmodem" "FUjr/QModem" "main"
UPDATE_PACKAGE "viking" "VIKINGYFY/packages" "main" "" "axonhub gecoosac miniupnpd sing-box luci-app-homeproxy luci-app-timewol luci-app-upnp luci-app-wolplus luci-app-wolultra"

UPDATE_PACKAGE "diskman" "sbwml/luci-app-diskman" "main"
UPDATE_PACKAGE "mosdns" "sbwml/luci-app-mosdns" "v5" "" "v2dat"
UPDATE_PACKAGE "openlist2" "sbwml/luci-app-openlist2" "main"
UPDATE_PACKAGE "qbittorrent" "sbwml/luci-app-qbittorrent" "master" "" "qt6base qt6tools rblibtorrent"
UPDATE_PACKAGE "quickfile" "sbwml/luci-app-quickfile" "main"

UPDATE_PACKAGE "ddns-go" "sirpdboy/luci-app-ddns-go" "main"
UPDATE_PACKAGE "netspeedtest" "sirpdboy/netspeedtest" "main" "" "homebox ookla-speedtest"
UPDATE_PACKAGE "netwizard" "sirpdboy/luci-app-netwizard" "main"
UPDATE_PACKAGE "partexp" "sirpdboy/luci-app-partexp" "main"
UPDATE_PACKAGE "timecontrol" "sirpdboy/luci-app-timecontrol" "main"

UPDATE_PACKAGE "natmapt" "muink/openwrt-natmapt" "master"
UPDATE_PACKAGE "stuntman" "muink/openwrt-stuntman" "master"
UPDATE_PACKAGE "luci-app-natmapt" "muink/luci-app-natmapt" "master"

UPDATE_PACKAGE "airpi3000m-fancontrol" "LianXia233/luci-app-airpi3000m-fancontrol" "main"
UPDATE_PACKAGE "chfs" "LianXia233/luci-app-chfs" "main"
UPDATE_PACKAGE "fm350" "LianXia233/luci-app-fm350" "main"
UPDATE_PACKAGE "h5000m-netmode" "LianXia233/luci-app-h5000m-netmode" "main"
UPDATE_PACKAGE "mt5700" "LianXia233/luci-app-mt5700" "main"
UPDATE_PACKAGE "mt5700m" "LianXia233/luci-app-mt5700m" "main"
UPDATE_PACKAGE "netmonitor" "LianXia233/luci-app-netmonitor" "main"
UPDATE_PACKAGE "qmodem-generic" "LianXia233/luci-app-qmodem-generic" "main"

#Lucky：仓库同时提供 lucky 二进制与 LuCI 界面
UPDATE_PACKAGE "lucky" "gdy666/luci-app-lucky" "main"

#HomeProxy：改用适配 sing-box 1.14.4 的分支
#VIKINGYFY/packages 里的 luci-app-homeproxy 面向 sing-box 1.15，配 1.14.x 会因配置 schema 变化启动失败
rm -rf ./package/packages/luci-app-homeproxy
UPDATE_PACKAGE "luci-app-homeproxy" "xchxtom/luci-app-homeproxy" "luci-app-homeproxy-singbox1.14.4"
#同一作者习惯 Windows 行尾，顺手归一，避免 Makefile/.prepare.sh 带 \r 在编译期报错
FIX_CRLF ./package/luci-app-homeproxy

#sing-box 固定到 1.14.4，与上面的 homeproxy 分支配套
SING_BOX_DIR="./package/packages/sing-box"
SING_BOX_MAKEFILE="$SING_BOX_DIR/Makefile"
SING_BOX_VERSION="1.14.4"
SING_BOX_HASH="0958ccd23b1ea9a141d715d15478b1e040fd04bcca19d8ff5529636b1b753e18"

if [ -f "$SING_BOX_MAKEFILE" ]; then
	echo -e "\nsing-box version pin to $SING_BOX_VERSION"
	sed -i "s/^PKG_UPSTREAM_VERSION:=.*/PKG_UPSTREAM_VERSION:=$SING_BOX_VERSION/" "$SING_BOX_MAKEFILE"
	sed -i "s/^PKG_HASH:=.*/PKG_HASH:=$SING_BOX_HASH/" "$SING_BOX_MAKEFILE"

	if grep -q "^PKG_UPSTREAM_VERSION:=$SING_BOX_VERSION$" "$SING_BOX_MAKEFILE" && grep -q "^PKG_HASH:=$SING_BOX_HASH$" "$SING_BOX_MAKEFILE"; then
		echo "sing-box pinned: $(grep -m1 '^PKG_UPSTREAM_VERSION:=' "$SING_BOX_MAKEFILE")"
	else
		echo "sing-box 版本固定失败，请检查 $SING_BOX_MAKEFILE"
		exit 1
	fi

	#上游 patches/ 全部按 sing-box 1.15.0-beta.1 的代码上下文编写，钉到 1.14.4 后打不上：
	#  100-fix-dns-tcp-close：1.15 把循环搬进了 protocol/dns 的 NewDNSConnection，1.14.4 还是
	#    HandleStreamDNSRequest 单次查询 + writeStreamResponse(conn,resp) 两参，3 个 hunk 全失配
	#  110-homeproxy-dns-ipv6-by-outbound / 120-add-homeproxy-native-tools：1.15 专属能力
	#    （dns.ipv6_by_outbound、sing-box tools urltest|yaml），1.14.4 版 homeproxy 并不引用
	#所以整套停用，回到上游 1.14.4 原版源码；目录改名而不是删除，方便日后回看补丁内容
	if [ -d "$SING_BOX_DIR/patches" ]; then
		rm -rf "$SING_BOX_DIR/patches.disabled-for-$SING_BOX_VERSION"
		mv "$SING_BOX_DIR/patches" "$SING_BOX_DIR/patches.disabled-for-$SING_BOX_VERSION"
		echo "sing-box upstream patches disabled (written for 1.15.0-beta.1):"
		ls -1 "$SING_BOX_DIR/patches.disabled-for-$SING_BOX_VERSION" | sed 's/^/  - /'
	fi
else
	echo "sing-box 源码目录不存在：$SING_BOX_DIR"
	exit 1
fi

#OpenVPN 客户端界面：immortalwrt/luci 已移除 luci-app-openvpn，从 openwrt/luci 24.10 分支单独提取
OPENVPN_SRC="./.luci-openvpn-src"
rm -rf "$OPENVPN_SRC" ./package/luci-app-openvpn
if git clone --depth=1 --single-branch --branch openwrt-24.10 https://github.com/openwrt/luci.git "$OPENVPN_SRC"; then
	cp -rf "$OPENVPN_SRC/applications/luci-app-openvpn" ./package/luci-app-openvpn
	rm -rf "$OPENVPN_SRC"

	#luci.mk 用 git 提交时间生成版本号，脱离仓库后需显式指定
	sed -i 's#^include \$(TOPDIR)/rules.mk$#include $(TOPDIR)/rules.mk\n\nPKG_VERSION:=24.10\nPKG_RELEASE:=1#' ./package/luci-app-openvpn/Makefile
	#原 Makefile 依赖 feeds/luci 的相对路径，移到 package/ 后改为绝对引用
	sed -i 's#include ../../luci.mk#include $(TOPDIR)/feeds/luci/luci.mk#' ./package/luci-app-openvpn/Makefile

	if grep -q "^PKG_VERSION:=24.10$" ./package/luci-app-openvpn/Makefile && grep -q "^include \$(TOPDIR)/feeds/luci/luci.mk$" ./package/luci-app-openvpn/Makefile; then
		echo "luci-app-openvpn imported from openwrt/luci openwrt-24.10"
	else
		echo "luci-app-openvpn 导入后修补失败"
		exit 1
	fi
else
	echo "luci-app-openvpn 克隆失败"
	exit 1
fi

#Docker 管理界面：替换为带 Compose 编排的版本（xchxtom/luci-dockerman-compose）
#feeds/luci 自带的 luci-app-dockerman 是 ucode 架构、没有 compose 页面，包名又完全相同，
#不删掉会被 buildroot 扫到并和本地包互相覆盖（谁先生效取决于扫描顺序），必须连同 feed 链接一起清掉
rm -rf ./feeds/*/applications/luci-app-dockerman \
	./feeds/*/*/luci-app-dockerman \
	./feeds/*/*/*/luci-app-dockerman \
	./package/feeds/*/luci-app-dockerman \
	./package/luci-app-dockerman

DOCKERMAN_SRC="./.luci-dockerman-src"
rm -rf "$DOCKERMAN_SRC"
if git clone --depth=1 --single-branch --branch main https://github.com/xchxtom/luci-dockerman-compose.git "$DOCKERMAN_SRC"; then
	#仓库采用标准 applications/<包名> 布局
	cp -rf "$DOCKERMAN_SRC/applications/luci-app-dockerman" ./package/luci-app-dockerman
	rm -rf "$DOCKERMAN_SRC"

	#该仓库在 Windows 下开发，文本文件全部是 CRLF，必须先归一为 LF
	FIX_CRLF ./package/luci-app-dockerman
	echo "luci-app-dockerman CRLF -> LF done"

	#上游若改回相对 include，复制到 package/ 下会失效，统一改成绝对路径
	sed -i 's#^include \.\./\.\./luci\.mk$#include $(TOPDIR)/feeds/luci/luci.mk#' ./package/luci-app-dockerman/Makefile

	if [ -f ./package/luci-app-dockerman/Makefile ] &&
		grep -q 'luci\.mk' ./package/luci-app-dockerman/Makefile &&
		grep -q '^PKG_VERSION:=' ./package/luci-app-dockerman/Makefile; then
		if grep -q $'\r' ./package/luci-app-dockerman/Makefile; then
			echo "::warning title=dockerman CRLF::Makefile 仍含 CRLF，上游可能改了文件名，请补充 FIX_CRLF 规则"
		fi
		echo "luci-app-dockerman (compose) imported: $(grep -m1 '^PKG_VERSION:=' ./package/luci-app-dockerman/Makefile)"
	else
		echo "luci-app-dockerman 导入失败，产出诊断信息："
		ls -la ./package/luci-app-dockerman || true
		head -n 20 ./package/luci-app-dockerman/Makefile 2>/dev/null | cat -A || true
		exit 1
	fi
else
	echo "luci-dockerman-compose 克隆失败"
	exit 1
fi

#确认关键插件源码目录就位
for DIR in ./package/luci-app-lucky/luci-app-lucky ./package/luci-app-lucky/lucky \
	./package/luci-app-easytier/luci-app-easytier ./package/luci-app-easytier/easytier \
	./package/luci-app-homeproxy ./package/luci-app-openvpn ./package/luci-app-dockerman \
	./package/packages/sing-box; do
	if [ -f "$DIR/Makefile" ]; then
		echo "OK: $DIR"
	else
		echo "MISSING: $DIR"
	fi
done

#luci-app-dockerman 全局必须唯一，否则 buildroot 会警告重复包、并可能用回 feeds 里的旧界面
DOCKERMAN_HITS=$(find ./package ./feeds -maxdepth 5 -type d -name "luci-app-dockerman" 2>/dev/null)
echo "luci-app-dockerman 源码位置："
echo "${DOCKERMAN_HITS:-（无）}"
if [ "$(echo "$DOCKERMAN_HITS" | grep -c .)" -ne 1 ]; then
	echo "警告：luci-app-dockerman 源码不唯一，可能出现重复包或用到旧版界面"
fi

#更新软件包版本
UPDATE_VERSION() {
	local PKG_NAME=$1
	local PKG_MARK=${2:-false}
	local PKG_FILES=$(find ./package/ ./feeds/packages/ -maxdepth 3 -type f -wholename "*/$PKG_NAME/Makefile")

	if [ -z "$PKG_FILES" ]; then
		echo "$PKG_NAME not found!"
		return
	fi

	echo -e "\n$PKG_NAME version update has started!"

	for PKG_FILE in $PKG_FILES; do
		local PKG_REPO=$(grep -Po "PKG_SOURCE_URL:=https://.*github.com/\K[^/]+/[^/]+(?=.*)" $PKG_FILE)
		local PKG_TAG=$(curl -sL "https://api.github.com/repos/$PKG_REPO/releases" | jq -r "map(select(.prerelease == $PKG_MARK)) | first | .tag_name")

		local OLD_VER=$(grep -Po "PKG_VERSION:=\K.*" "$PKG_FILE")
		local OLD_URL=$(grep -Po "PKG_SOURCE_URL:=\K.*" "$PKG_FILE")
		local OLD_FILE=$(grep -Po "PKG_SOURCE:=\K.*" "$PKG_FILE")
		local OLD_HASH=$(grep -Po "PKG_HASH:=\K.*" "$PKG_FILE")

		local PKG_URL=$([[ "$OLD_URL" == *"releases"* ]] && echo "${OLD_URL%/}/$OLD_FILE" || echo "${OLD_URL%/}")

		local NEW_VER=$(echo $PKG_TAG | sed -E 's/[^0-9]+/\./g; s/^\.|\.$//g')
		local NEW_URL=$(echo $PKG_URL | sed "s/\$(PKG_VERSION)/$NEW_VER/g; s/\$(PKG_NAME)/$PKG_NAME/g")
		local NEW_HASH=$(curl -sL "$NEW_URL" | sha256sum | cut -d ' ' -f 1)

		echo "old version: $OLD_VER $OLD_HASH"
		echo "new version: $NEW_VER $NEW_HASH"

		if [[ "$NEW_VER" =~ ^[0-9].* ]] && dpkg --compare-versions "$OLD_VER" lt "$NEW_VER"; then
			sed -i "s/PKG_VERSION:=.*/PKG_VERSION:=$NEW_VER/g" "$PKG_FILE"
			sed -i "s/PKG_HASH:=.*/PKG_HASH:=$NEW_HASH/g" "$PKG_FILE"
			echo "$PKG_FILE version has been updated!"
		else
			echo "$PKG_FILE version is already the latest!"
		fi
	done
}

#UPDATE_VERSION "软件包名" "测试版，true，可选，默认为否"
#UPDATE_VERSION "sing-box"

#引入私有扩展脚本
if [ -f "$GITHUB_WORKSPACE/Scripts/PRIVATE.sh" ]; then
	source "$GITHUB_WORKSPACE/Scripts/PRIVATE.sh"
fi
