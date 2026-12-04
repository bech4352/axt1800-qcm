# OpenWrt 25.12.6 for the GL.iNet GL-AXT1800 (Slate AX)

This source port targets the Slate AX with Qualcomm NSS wired routing, ECM flow acceleration and ath11k Wi-Fi offload. The board seed selects the 512 MiB ath11k profile. The NSS feed selects IPQ60xx firmware 11.4. Mesh offload is disabled.

## Build from source

On a Linux host with the [OpenWrt build prerequisites](https://openwrt.org/docs/guide-developer/toolchain/install-buildsystem), clone this repository. From its root, run the following with a configured Git identity.

```sh
umask 022
git clone --branch v25.12.6 --depth 1 https://github.com/openwrt/openwrt.git openwrt
git -C openwrt switch -c custom/slate-ax-nss
(cd openwrt && git am ../patches/*.patch)
cd openwrt
./scripts/feeds update -a
./scripts/feeds install -a
cp configs/gl-axt1800-nss.config .config
make defconfig
make -j4 download
make -j4
```

To customize installed packages, run `make menuconfig` after `make defconfig`. Image outputs go to `bin/targets/qualcommax/ipq60xx/`. The board profile is `glinet_gl-axt1800`. The GL-AX1800 has a separate profile.

## Source revisions

| Component | Revision |
| --- | --- |
| OpenWrt v25.12.6 | `64900e756efa667774214f9c6b17c113222e01f7` |
| Qosmio 25.12-nss donor | `d6848fa2ea00193b5b7d3973e3990da7f608027c` |
| Qosmio NSS package feed | `0d970dbf0185e3f53709bd803e8a466598023c57` |
| Linux / wireless backports | 6.12.112 / 6.18.55 |

The first patch carries the donor integration and pins the package feeds. The subsequent patches adapt it to this release and board. The firmware comes from the NSS feed at build time.

## Verification

The source configuration and kernel and wireless patch preparation passed. The board DTB compiled with the Slate AX compatible string, NSS nodes and ath11k firmware memory mode 1. Runtime verification requires the physical router. Test routed LAN-to-WAN and Wi-Fi-to-WAN flows separately between external hosts and check that ECM accelerated-flow and NSS packet counters increase during each test.
