#!/bin/bash
# SPDX-License-Identifier: MIT
# 内核配置兜底：冷缓存构建时，Kernel/Configure 生成的 .config 只来自
# target/linux/*/config-6.18 + 包 KCONFIG 覆盖，没有经过一轮完整 oldconfig；
# 一旦某个 kmod 把原本关闭的子系统打开（例如 kmod-dsa 打开 NET_DSA），
# 内核里那些「隐藏子符号」就会变成 NEW，make syncconfig 转成交互式提问，
# 碰到没有 default 的新符号（如 NET_DSA_TAG_RTL9303_8021AD）直接 EOF 报错。
# 这里在 Kernel/Configure/Default 里、headers_install 之前补一次 olddefconfig，
# 让所有新符号按 Kconfig 默认值落定，彻底避免交互式提问。

KD="./include/kernel-defaults.mk"
[ -f "$KD" ] || { echo "找不到 $KD（当前目录：$(pwd)）"; exit 1; }

if grep -q 'KERNEL_MAKE) olddefconfig' "$KD"; then
	echo "kernel olddefconfig 钩子已存在"
else
	awk '
		!done && /INSTALL_HDR_PATH=\$\(LINUX_DIR\)\/user_headers headers_install/ {
			print "\t$(_SINGLE)$(KERNEL_MAKE) olddefconfig"
			done = 1
		}
		{ print }
	' "$KD" > "$KD.tmp" && mv "$KD.tmp" "$KD"
fi

if grep -q 'KERNEL_MAKE) olddefconfig' "$KD"; then
	echo "kernel olddefconfig 钩子已就位："
	grep -n 'olddefconfig' "$KD"
else
	echo "kernel olddefconfig 钩子插入失败，请检查 $KD"
	exit 1
fi
