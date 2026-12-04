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

The complete build passed for OpenWrt 25.12.6 and Linux 6.12.112. The sysupgrade metadata lists both `glinet,gl-axt1800` and the vendor board ID `glinet,axt1800`. The SquashFS payload contains the NSS firmware, the host driver, ECM and ath11k with Wi-Fi offload enabled. The initramfs FIT selects the Slate AX device tree. The default management interface in this build is SSH. Select `luci` in menuconfig for the web interface.

Images, checksums and matching packages are available in [GitHub Releases](https://github.com/miercolesv/axt1800-qcm/releases). This build awaits a physical boot test. To verify acceleration after boot, start with plain wired WAN routing and test from two external hosts. Run a second routed test from a Wi-Fi client. Check the NSS IPv4 and Wi-Fi counters before and during the corresponding transfers.

```sh
cat /sys/module/ath11k/parameters/nss_offload
cat /sys/kernel/debug/qca-nss-drv/stats/ipv4
cat /sys/kernel/debug/qca-nss-drv/stats/wifili
```
