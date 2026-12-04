# OpenWrt 25.12.6 for the GL.iNet GL-AXT1800 (Slate AX)

This source port targets the Slate AX with Qualcomm NSS wired routing, ECM flow acceleration and ath11k Wi-Fi offload. The board seed selects the 512 MiB ath11k profile. The NSS feed selects IPQ60xx firmware 11.4. Mesh offload is disabled.

## Build from source

On a Linux host with the [OpenWrt build prerequisites](https://openwrt.org/docs/guide-developer/toolchain/install-buildsystem), run this command from the port directory. Supply a new working directory. Budget space for a full OpenWrt toolchain build.

```sh
./build.sh ./openwrt-clean
```

The script sets umask 022 before cloning OpenWrt, applying patches, fetching feeds and running make. It checks the upstream revision. The fourth patch checks service permissions during root filesystem assembly. The board seed includes the standard LuCI web interface and its uHTTPd web server. Set `JOBS` to change the default of four parallel jobs.

Image outputs go to `bin/targets/qualcommax/ipq60xx/`. The board profile is `glinet_gl-axt1800`. The GL-AX1800 has a separate profile.

## Travel networking

- Use **Services → Travelmate** to create the Wi-Fi uplink `trm_wwan` and add a saved hotel or hotspot network. The interface wizard assigns it to the WAN firewall zone.
- Connect a phone over USB and enable tethering. On iOS, accept **Trust This Computer** if prompted. In **Network → Interfaces**, add a DHCP client named `tether`, select the phone's USB Ethernet device from the device list, and assign it to the WAN firewall zone. The image includes RNDIS, CDC Ethernet, CDC-NCM and iPhone tether drivers.
- In **Network → MultiWAN Manager**, enable tracking for `wan` and whichever backup interfaces you configured. Give each interface a different route metric in **Network → Interfaces**. Under MultiWAN members, use ascending metrics for the preferred order, for example wired WAN, Wi-Fi, then phone. Add those members to one policy and select it for the default IPv4 rule. Existing connections may reconnect when the uplink changes.
- In **Network → Interfaces**, create a WireGuard tunnel, or import a provider profile under **VPN → OpenVPN**. In **Services → Policy Routing**, enable PBR and create a policy selecting the tunnel and matching the clients or destinations that should use it. Verify the selected public IP from a client. When using MultiWAN and VPN policies together, repeat that check after a failover. If acceleration changes the result, stop ECM with `/etc/init.d/qca-nss-ecm stop` and repeat the test to isolate acceleration from routing.

## Source revisions

| Component | Revision |
| --- | --- |
| OpenWrt v25.12.6 | `64900e756efa667774214f9c6b17c113222e01f7` |
| Qosmio 25.12-nss donor | `d6848fa2ea00193b5b7d3973e3990da7f608027c` |
| Qosmio NSS package feed | `0d970dbf0185e3f53709bd803e8a466598023c57` |
| Linux / wireless backports | 6.12.112 / 6.18.55 |

The first patch carries the donor integration and pins the package feeds. The subsequent patches adapt it to this release and board. The firmware comes from the NSS feed at build time.

## Verification

The published `builds/25.12.6-nss.1` artifacts have root-only access to the musl loader and libgcc. Normal startup stalls at ubus. The directory modes in the checkout matter because the OpenWrt packaging recipes preserve modes when copying base files and libraries. Reusing an old checkout or binary package can carry these modes into a new image.

The [permission-corrected factory and sysupgrade downloads](https://github.com/bech4352/axt1800-qcm/tree/builds/25.12.6-nss.1-permissions/firmware) repackage the published kernel and root filesystem. Shared paths were compared with the official OpenWrt 25.12.6 image for this board. For the extra /init file the reference is the executable script in the pinned OpenWrt checkout. Those archived images provide SSH by default. New builds also include LuCI. The first serial checkpoint is `procd: - init -`. From a normal shell, run `ubus call system board` to check board identity and message bus operation.

For the GL-AXT1800 U-Boot web recovery page use `factory.ubi`. The stock GL.iNet firmware upgrade page takes `factory.bin` with settings preservation disabled. An already running OpenWrt installation uses `sysupgrade.bin`. Recovery replaces the installed firmware and can clear settings. [OpenWrt board installation instructions](https://github.com/openwrt/openwrt/commit/c3f2bb7afc72a6b6af99ff466bc22d9f123e36ab)

To verify acceleration after boot, start with plain wired WAN routing and test from two external hosts. Run a second routed test from a Wi-Fi client. Check the NSS IPv4 and Wi-Fi counters before and during the corresponding transfers.

```sh
cat /sys/module/ath11k/parameters/nss_offload
cat /sys/kernel/debug/qca-nss-drv/stats/ipv4
cat /sys/kernel/debug/qca-nss-drv/stats/wifili
```
