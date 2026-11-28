# Copyright (C) 2018-2019 Lienol
#
# This is free software, licensed under the Apache License, Version 2.0 .
#

include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-adguardhome
PKG_VERSION:=1.19
PKG_MAINTAINER:=admin

LUCI_TITLE:=LuCI app for AdGuard Home
LUCI_DEPENDS:=+!wget&&!curl:curl
LUCI_PKGARCH:=all
LUCI_DESCRIPTION:=A powerful LuCI interface for managing AdGuard Home - a DNS-based ad and tracker blocker that protects all devices on your network

define Package/$(PKG_NAME)/conffiles
/etc/config/AdGuardHome
endef

define Package/$(PKG_NAME)/preinst
#!/bin/sh
	uci -q batch <<-EOF >/dev/null 2>&1
		delete ucitrack.@AdGuardHome[-1]
		add ucitrack AdGuardHome
		set ucitrack.@AdGuardHome[-1].init=AdGuardHome
		commit ucitrack
	EOF
	rm -f /tmp/luci-indexcache
exit 0
endef

define Package/$(PKG_NAME)/postinst
#!/bin/sh
	# 安装后修正脚本执行权限，避免 /etc/init.d/AdGuardHome 因打包时权限为 0644 而无法执行
	[ -n "$${IPKG_INSTROOT}" ] || chmod 755 /etc/init.d/AdGuardHome 2>/dev/null
	# 辅助脚本由 cron/procd 直接调用，同样需要可执行权限
	[ -n "$${IPKG_INSTROOT}" ] || chmod 755 /usr/share/AdGuardHome/*.sh 2>/dev/null
	/etc/init.d/AdGuardHome enable >/dev/null 2>&1
	enable=$(uci get AdGuardHome.AdGuardHome.enabled 2>/dev/null)
	if [ "$enable" == "1" ]; then
		/etc/init.d/AdGuardHome reload >/dev/null 2>&1
	fi
	rm -f /tmp/luci-indexcache
	rm -f /tmp/luci-modulecache/*
exit 0
endef

define Package/$(PKG_NAME)/prerm
#!/bin/sh
if [ -z "$${IPKG_INSTROOT}" ]; then
uci -q batch <<-EOF >/dev/null 2>&1
	delete ucitrack.@AdGuardHome[-1]
	commit ucitrack
EOF
fi
exit 0
endef

include $(TOPDIR)/feeds/luci/luci.mk

# call BuildPackage - OpenWrt buildroot signature
