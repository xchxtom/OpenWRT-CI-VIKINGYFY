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

#ZMesh 无线 Mesh 组网与 802.11k/v/r 漫游：仓库根含 zmesh 与 luci-app-zmesh 两个包目录
UPDATE_PACKAGE "zmesh" "fxfall/zmesh" "main"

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

#Docker 管理界面：feeds 自带的 ucode 版 luci-app-dockerman 保持原样，不再做整包替换；
#Compose 编排以独立叠加包 luci-app-dockerman-compose 接入（零改动原包，卸载即恢复）
#该插件是纯脚本 + 静态资源（LUCI_PKGARCH=all），仓库根目录就是 OpenWrt 包目录
if [ -e ./package/luci-app-dockerman ]; then
	echo "警告：./package/luci-app-dockerman 存在，会覆盖 feeds 里的 ucode 版 Dockerman，请移除后再编译"
fi

UPDATE_PACKAGE "dockerman-compose" "xchxtom/luci-app-dockerman-compose" "main"
#开发机在 Windows，仓库文本文件可能是 CRLF，先归一为 LF
FIX_CRLF ./package/luci-app-dockerman-compose
#后台任务脚本必须可执行（GitHub 上由 Windows 提交，git mode 为 100644，装进固件是 0644）
chmod 755 ./package/luci-app-dockerman-compose/root/usr/libexec/dockerman/compose-job.sh 2>/dev/null || true

if [ -f ./package/luci-app-dockerman-compose/Makefile ] &&
	grep -q 'luci\.mk' ./package/luci-app-dockerman-compose/Makefile &&
	grep -q '^PKG_VERSION:=' ./package/luci-app-dockerman-compose/Makefile; then
	if grep -q $'\r' ./package/luci-app-dockerman-compose/Makefile; then
		echo "::warning title=dockerman-compose CRLF::Makefile 仍含 CRLF，请检查 .gitattributes / FIX_CRLF 规则"
	fi
	echo "luci-app-dockerman-compose imported: $(grep -m1 '^PKG_VERSION:=' ./package/luci-app-dockerman-compose/Makefile)"
else
	echo "luci-app-dockerman-compose 导入失败，产出诊断信息："
	ls -la ./package/luci-app-dockerman-compose || true
	head -n 20 ./package/luci-app-dockerman-compose/Makefile 2>/dev/null | cat -A || true
	exit 1
fi

#无线中继配置助手：relayd 伪桥接 / WDS 真桥接二选一（同网段、由上级路由分配 IP）
#纯脚本 + 静态资源（LUCI_PKGARCH=all），仓库根目录就是 OpenWrt 包目录
UPDATE_PACKAGE "wifirelay" "xchxtom/luci-app-wifirelay" "main"
#开发机在 Windows，仓库文本文件可能是 CRLF，先归一为 LF
FIX_CRLF ./package/luci-app-wifirelay

if [ -f ./package/luci-app-wifirelay/Makefile ] &&
	grep -q 'luci\.mk' ./package/luci-app-wifirelay/Makefile &&
	grep -q '^PKG_VERSION:=' ./package/luci-app-wifirelay/Makefile; then
	if grep -q $'\r' ./package/luci-app-wifirelay/Makefile; then
		echo "::warning title=wifirelay CRLF::Makefile 仍含 CRLF，请检查 .gitattributes / FIX_CRLF 规则"
	fi
	echo "luci-app-wifirelay imported: $(grep -m1 '^PKG_VERSION:=' ./package/luci-app-wifirelay/Makefile)"
else
	echo "luci-app-wifirelay 导入失败，产出诊断信息："
	ls -la ./package/luci-app-wifirelay || true
	head -n 20 ./package/luci-app-wifirelay/Makefile 2>/dev/null | cat -A || true
	exit 1
fi

#确认关键插件源码目录就位
for DIR in ./package/luci-app-lucky/luci-app-lucky ./package/luci-app-lucky/lucky \
	./package/luci-app-easytier/luci-app-easytier ./package/luci-app-easytier/easytier \
	./package/luci-app-homeproxy ./package/luci-app-openvpn ./package/luci-app-dockerman-compose \
	./package/luci-app-wifirelay \
	./package/zmesh/zmesh ./package/zmesh/luci-app-zmesh \
	./package/luci-app-quickfile/quickfile ./package/luci-app-quickfile/luci-app-quickfile \
	./package/packages/sing-box; do
	if [ -f "$DIR/Makefile" ]; then
		echo "OK: $DIR"
	else
		echo "MISSING: $DIR"
	fi
done

#luci-app-dockerman 应只来自 feeds（ucode 版）；./package/luci-app-dockerman 不应存在
if [ -d ./package/luci-app-dockerman ]; then
	echo "警告：./package/luci-app-dockerman 存在，可能覆盖 feeds 的 ucode 版 Dockerman"
fi
if [ -f ./package/luci-app-dockerman-compose/Makefile ]; then
	echo "OK: luci-app-dockerman-compose 源码就位"
else
	echo "警告：luci-app-dockerman-compose 源码缺失"
fi
if [ -f ./package/luci-app-wifirelay/Makefile ]; then
	echo "OK: luci-app-wifirelay 源码就位"
else
	echo "警告：luci-app-wifirelay 源码缺失"
fi

#=== 固件实测问题修复（2026-12-15，编译前改源码）===
# 1.homeproxy：luci 的 network.getHostHints() 返回 Hosts 实例（getIPHints/getMACHints 在原型上），
#   client.js 写成 hosts = data[2]?.hosts 只拿到裸对象，首页报
#   "TypeError: hosts.getIPHints is not a function or its return value is not iterable"。
# 2.dockerman：事件页把浏览器时间作为 events 的 until 传给 rpcd；路由器时钟落后时 until 落在未来，
#   /events 流不会结束，rpcd 的 ucode worker 被永久占住（整页卡死，只能重启恢复）。
#   在 rpc 层把 until 夹到路由器当前时间，并兼容 Docker 29 返回的 application/jsonl。
# 3.lucky 3.5.0：首次初始化把 *.lkcf 写成 0666，而其自身安全读取逻辑拒绝组/其他可写的配置，
#   LuCI 报 "Cannot safely read base configuration; check its size and permissions, then refresh."。
#   启动时收紧到 0600，并在启动后十余秒内补刷一次（模块文件是启动过程中逐个生成的）。
HOMEPROXY_CLIENT="./package/luci-app-homeproxy/htdocs/luci-static/resources/view/homeproxy/client.js"
LUCKY_INIT="./package/luci-app-lucky/lucky/files/lucky.init"
DOCKERMAN_RPC="$(find ./feeds/luci/applications/luci-app-dockerman ./package/feeds/luci/luci-app-dockerman -type f -name docker_rpc.uc 2>/dev/null | head -n 1)"
if [ -z "$DOCKERMAN_RPC" ]; then
	DOCKERMAN_RPC="$(find ./feeds ./package -type f -name docker_rpc.uc 2>/dev/null | head -n 1)"
fi
echo "dockerman rpc 源文件: ${DOCKERMAN_RPC:-未找到}"

python3 - "$HOMEPROXY_CLIENT" "$LUCKY_INIT" "$DOCKERMAN_RPC" <<'PY'
import sys
from pathlib import Path

def fail(msg):
    print("::error title=固件运行时修复::" + msg)
    sys.exit(1)

def read_text(path):
    p = Path(path)
    if not p.is_file():
        fail(f"文件不存在: {path}")
    return p.read_text(encoding='utf-8')

def write_text(path, s):
    Path(path).write_text(s, encoding='utf-8', newline='\n')

# --- 1. homeproxy: 传 Hosts 实例，而不是裸 hosts 字典 ---
hp = sys.argv[1]
s = read_text(hp)
if 'hosts = data[2]?.hosts,' in s:
    s = s.replace('hosts = data[2]?.hosts,', 'hosts = data[2],', 1)
    write_text(hp, s)
    print("[fix] homeproxy client.js: hosts = data[2]（保留 Hosts 原型方法 getIPHints）")
elif 'hosts = data[2],' in s:
    print("[ok] homeproxy client.js 已是修复版本")
else:
    fail("homeproxy client.js 未找到 hosts = data[2]?.hosts, 修补点")

# --- 2. lucky: 启动时/启动后把配置权限收紧到 0600 ---
lp = sys.argv[2]
s = read_text(lp)
changed = False
chmod_line = '\tchmod 600 "$config_dir"/*.lkcf 2>/dev/null\n'
if chmod_line not in s:
    anchor = '\tumask 077\n\tmkdir -p "$config_dir" || return 1\n'
    if s.count(anchor) != 1:
        fail("lucky.init 未找到 mkdir -p 锚点")
    s = s.replace(anchor, anchor + chmod_line, 1)
    changed = True
if '# Lucky 3.5.0 首次初始化会把' not in s:
    anchor2 = '\tprocd_open_instance "$section"\n'
    if s.count(anchor2) != 1:
        fail("lucky.init 未找到 procd_open_instance 锚点")
    bg = '''\t# Lucky 3.5.0 首次初始化会把 *.lkcf 写成 0666，而自身安全读取逻辑拒绝组/其他可写的
\t# 配置（LuCI 报 "Cannot safely read base configuration"）。模块文件是启动过程中逐个
\t# 生成的，所以在启动后持续十余秒把配置收紧到 0600；后续保存会保留已有文件权限。
\t(
\t\t_i=0
\t\twhile [ "$_i" -lt 15 ]; do
\t\t\tsleep 1
\t\t\t_i=$((_i + 1))
\t\t\tchmod 600 "$config_dir"/*.lkcf 2>/dev/null
\t\tdone
\t) </dev/null >/dev/null 2>&1 &

'''
    s = s.replace(anchor2, bg + anchor2, 1)
    changed = True
if changed:
    write_text(lp, s)
    print("[fix] lucky init: 启动时及启动后 15s 内把 *.lkcf 收紧到 0600")
else:
    print("[ok] lucky init 已是修复版本")

# --- 3. dockerman: events until 夹到路由器当前时间 + 解析 application/jsonl ---
dp = sys.argv[3]
if not dp:
    fail("未找到 luci-app-dockerman 的 docker_rpc.uc")
s = read_text(dp)
changed = False
ev_old = "\tevents:  { args: { query: { 'since': '', 'until': `${time()}`, 'filters': '' } }, call: (request) => call_docker('GET', '/events', { query: request?.args?.query }) },"
ev_new = "\tevents:  { args: { query: { 'since': '', 'until': `${time()}`, 'filters': '' } }, call: (request) => { let q = request?.args?.query || {}; let now = time(); let since = int(q.since) || 0; let until = int(q.until) || now; if (until > now) until = now; if (until < since) until = since; return call_docker('GET', '/events', { query: { since: `${since}`, until: `${until}`, filters: q.filters || '' } }); } },"
if ev_old in s:
    s = s.replace(ev_old, ev_new, 1)
    changed = True
elif 'if (until > now) until = now' not in s:
    fail("docker_rpc.uc 未找到 events 定义行")
ct_old = "\tif (response_headers['content-type'] === 'application/json' && response_body) {"
ct_new = "\tif ((response_headers['content-type'] === 'application/json' || response_headers['content-type'] === 'application/jsonl') && response_body) {"
if ct_old in s:
    s = s.replace(ct_old, ct_new, 1)
    changed = True
elif "'application/jsonl'" not in s:
    fail("docker_rpc.uc 未找到 content-type 判断行")
if changed:
    write_text(dp, s)
    print("[fix] docker_rpc.uc: events until 夹到路由器时间，兼容 application/jsonl")
else:
    print("[ok] docker_rpc.uc 已是修复版本")
PY
if [ $? -ne 0 ]; then
	echo "固件实测修复补丁应用失败，终止编译"
	exit 1
fi

#=== 4. dockerman-compose：后台任务启动器（2026-12-18）===
# 现象：Compose 编排页所有动作（启动/停止/构建…）都报「启动后台任务失败（rc=1）」。
# 根因：BusyBox start-stop-daemon -S 会先扫描 /proc 匹配同命令进程，原实现用 -x /bin/sh
#   启动脚本；系统里常驻的 /bin/sh 脚本（如 homeproxy 的 clean_log.sh）会被误判成
#   「/bin/sh is already running」直接返回 rc=1；另外云编仓库丢了脚本 +x 位（设备上 0644）。
# 修法：改用脚本自身路径 -x JOB_SCRIPT 作为匹配/执行目标（不会命中任何 /bin/sh 进程），
#   启动前 mkdir_p 运行目录并兜底 chmod 755；启动失败时清掉 pid=0 的 running 状态。
COMPOSE_UC="./package/luci-app-dockerman-compose/root/usr/share/rpcd/ucode/dockerman_compose.uc"
echo "dockerman-compose uc: $COMPOSE_UC"
python3 - "$COMPOSE_UC" <<'PY'
import sys
from pathlib import Path

p = sys.argv[1]
if not p or not Path(p).is_file():
    print("::error title=dockerman-compose 修复::未找到 " + str(p))
    sys.exit(1)

s = Path(p).read_text(encoding="utf-8").replace("\r\n", "\n")
if "'-x', JOB_SCRIPT" in s:
    print("[ok] dockerman_compose.uc 已是修复版本")
    sys.exit(0)

old1 = "\tlet key = job_key(d);\n\t// 先写好初始状态，消除前端第一次轮询时的竞态\n"
new1 = (
    "\tlet key = job_key(d);\n"
    "\t// 运行期目录在 tmpfs 上，重启后不存在；先建好，初始状态才不会写丢\n"
    "\tmkdir_p(RUNDIR);\n"
    "\t// 云编仓库在 Windows 提交会丢可执行位（设备上是 0644），每次启动前兜底修正\n"
    "\tlet jst = fs.stat(JOB_SCRIPT);\n"
    "\tif (!jst || jst.type != 'file')\n"
    "\t\treturn { ok: false, error: `后台任务脚本缺失：${JOB_SCRIPT}` };\n"
    "\ttry { fs.chmod(JOB_SCRIPT, 0755); } catch { }\n\n"
    "\t// 先写好初始状态，消除前端第一次轮询时的竞态\n"
)
old2 = "\tlet rc = system([ 'start-stop-daemon', '-S', '-b', '-x', '/bin/sh', '--',\n\t\tJOB_SCRIPT, key, d, action ]);"
new2 = (
    "\t// 不能再用 -x /bin/sh：BusyBox start-stop-daemon -S 会先扫描 /proc 匹配同命令进程，\n"
    "\t// -x /bin/sh 会命中系统里常驻的 shell 脚本（如 homeproxy 的 clean_log.sh），\n"
    "\t// 直接判定 \"/bin/sh is already running\" 返回 rc=1 → 所有动作都报「启动后台任务失败」。\n"
    "\t// 改用脚本自身路径作为匹配/执行目标（shebang 为 /bin/sh），不会与任何 /bin/sh 进程冲突。\n"
    "\tlet rc = system([ 'start-stop-daemon', '-S', '-b', '-x', JOB_SCRIPT, '--',\n"
    "\t\tkey, d, action ]);"
)
old3 = "\t// start-stop-daemon 成功返回 0；作业脚本自己会覆盖状态文件\n\tif (rc != 0)\n\t\treturn { ok: false, error: `启动后台任务失败（rc=${rc}）` };"
new3 = (
    "\t// start-stop-daemon 成功返回 0；作业脚本自己会覆盖状态文件\n"
    "\tif (rc != 0) {\n"
    "\t\t// 别留下 pid=0 的 running 状态，否则之后每次都会被判成「已有任务在运行」\n"
    "\t\tfs.unlink(`${RUNDIR}/${key}.status`);\n"
    "\t\treturn { ok: false, error: `启动后台任务失败（rc=${rc}）` };\n"
    "\t}"
)

for name, old in (("key/mkdir", old1), ("start-stop-daemon", old2), ("rc!=0", old3)):
    if s.count(old) != 1:
        print("::error title=dockerman-compose 修复::未找到修补锚点 " + name)
        sys.exit(1)

s = s.replace(old1, new1, 1).replace(old2, new2, 1).replace(old3, new3, 1)
Path(p).write_text(s, encoding="utf-8", newline="\n")
print("[fix] dockerman_compose.uc: 后台任务改用脚本自身路径启动，避开 -x /bin/sh 误判")
PY
if [ $? -ne 0 ]; then
	echo "dockerman-compose 后台任务启动器修复失败，终止编译"
	exit 1
fi

# Migrate both imported packages and the real feed directories behind package/feeds.
MIGRATE_RUST_PACKAGE_HELPERS() {
	local makefile
	while IFS= read -r -d '' makefile; do
		if grep -Fq 'feeds/packages/lang/rust/rust-package.mk' "$makefile"; then
			# Dynamic Rust binaries also need the target libstd package at runtime.
			sed -i "s/\$(RUST_ARCH_DEPENDS)/\$(RUST_PKG_DEPENDS)/g" "$makefile"
			# In-tree sources with a lockfile but no vendor tree need registry access.
			if [[ -f ${makefile%/*}/src/Cargo.lock && ! -d ${makefile%/*}/src/vendor ]] && ! grep -q '^CARGO_PKG_ARGS' "$makefile"; then
				sed -i '/^include .*rust-package\.mk$/a CARGO_PKG_ARGS:=--locked' "$makefile"
			fi
			# Tarball sources without a vendor tree (e.g. quickfile) also need crates.io access:
			# core include/rust-package.mk forces --offline, so drop it while keeping --locked.
			if ! grep -q '^CARGO_PKG_ARGS' "$makefile"; then
				sed -i '/^include .*rust-package\.mk$/a CARGO_PKG_ARGS:=$(filter-out --offline,$(CARGO_PKG_ARGS))' "$makefile"
			fi
		fi
		sed -i \
			-e "s|\$(TOPDIR)/feeds/packages/lang/rust/rust-package.mk|\$(TOPDIR)/include/rust-package.mk|g" \
			-e "s|\$(TOPDIR)/feeds/packages/lang/rust/rust-host-build.mk|\$(TOPDIR)/include/rust-host-build.mk|g" \
			-e "s|\$(TOPDIR)/feeds/packages/lang/rust/rust-values.mk|\$(TOPDIR)/include/rust-values.mk|g" \
			-e '/^PKG_BUILD_DEPENDS:=rust\/host$/d' \
			-e 's|^PKG_BUILD_DEPENDS:=rust/host[[:blank:]]\+|PKG_BUILD_DEPENDS:=|' \
			"$makefile"
	done < <(find ./package ./feeds -type f -name Makefile -exec grep -lZF \
		-e 'feeds/packages/lang/rust/' -e 'PKG_BUILD_DEPENDS:=rust/host' {} +)
}
MIGRATE_RUST_PACKAGE_HELPERS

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
