#!/bin/sh
set -eu

# Git and the feed checkouts create files that the build later copies with cp -p.
umask 022
port=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
tree=${1:-openwrt}
jobs=${JOBS:-4}

if [ -e "$tree" ] || [ -L "$tree" ]; then
    echo "$tree already exists. Choose a new directory for the clean build." >&2
    exit 1
fi

git clone --branch v25.12.6 --depth 1 https://github.com/openwrt/openwrt.git "$tree"
cd "$tree"
if [ "$(git rev-parse HEAD)" != 64900e756efa667774214f9c6b17c113222e01f7 ]; then
    echo 'Unexpected OpenWrt revision' >&2
    exit 1
fi
git switch -c custom/slate-ax-nss
git -c user.name='Slate AX Build' -c user.email=build@localhost am "$port"/patches/*.patch
./scripts/feeds update -a
./scripts/feeds install -a
cp configs/gl-axt1800-nss.config .config
make defconfig
for package in luci luci-ssl vnstat2 luci-app-vnstat2 luci-app-mwan3 luci-app-travelmate luci-app-pbr \
    luci-proto-wireguard luci-app-openvpn openvpn-openssl \
    kmod-usb-net-rndis kmod-usb-net-cdc-ncm kmod-usb-net-ipheth usbmuxd; do
    if ! grep -qx "CONFIG_PACKAGE_${package}=y" .config; then
        echo "Missing required package in the resolved configuration: $package" >&2
        exit 1
    fi
done
make -j"$jobs" download
make -j"$jobs"
