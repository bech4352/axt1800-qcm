# Slate AX NSS firmware with LuCI

These OpenWrt 25.12.6 images target the GL.iNet **GL-AXT1800 (Slate AX)**. They use the kernel, NSS modules and corrected base filesystem from the permission-corrected build. The standard LuCI collection and its 28 dependencies were installed from signed OpenWrt 25.12.6 package indexes for aarch64_cortex-a53. The completed firmware contains 185 packages. The package versions are listed in packages.manifest.

| Installation method | Image |
| --- | --- |
| Upgrade an existing OpenWrt installation through LuCI | slate-ax-nss-luci-sysupgrade.bin |
| GL-AXT1800 U-Boot web recovery | slate-ax-nss-luci-factory.ubi |
| Stock GL.iNet firmware upgrade page | slate-ax-nss-luci-factory.bin |

Back up settings before flashing. Verify the download against SHA256SUMS. For stock GL.iNet installation, clear the settings preservation option. [Board installation notes](https://github.com/openwrt/openwrt/commit/c3f2bb7afc72a6b6af99ff466bc22d9f123e36ab)

The images were checked for board metadata, UBI layout, package versions, base permissions, and matching kernel, driver and firmware payloads. In an ARM64 VM with a generic kernel, the packaged rpcd and uHTTPd services started through their init scripts and served the LuCI login page. Physical Slate AX boot and radio operation with this image still need hardware verification.
