# meta-custom

This bitbake layer contains Altera SoCFPGA core's metadata of design/device tree/configurations for u-boot and Linux kernel.
Refer the following README.md files for more details.

# U-Boot
For detailed instructions and customization guidance, refer to: `meta-custom/recipes-bsp/u-boot/README.md`

- Device Tree - Describes how to use in-tree or custom U-Boot device trees.
- Configuration fragments - Steps to generate, apply, and include custom U-Boot configuration changes using fragments.
- Source patching - How to create & apply patches to the U-Boot source within the Yocto build system.

# Linux Kernel
For detailed instructions and customization guidance, refer to: `meta-custom/recipes-kernel/linux/README.md`

- Device Tree - Describes how to use in-tree or custom device trees.
- Configuration fragments - Steps to generate, apply, and include custom Linux Kernel configuration changes using fragments.
- Source patching - How to create & apply patches to the Linux Kernel source within the Yocto build system.

# FPGA Bitstream
For details on FPGA bitstream handling, refer to: `meta-custom/recipes-fpga/fpga-bitstream/README.md`

- Core RBF FPGA configuration - Instructions for integrating the core.rbf file into the Yocto build system, enabling automatic deployment as part of the image build.

# TSN Config-3
TSN Config-3 (MDK concurrent 3x2.5G) specific content ported from the GSRD 1.0 `meta-altera-tsn-sgmii` layer:

- `recipes-kernel/linux/device-tree/tsn_cfg3_mdk_3x2.5g.dts` - Linux device tree for the 3x2.5G design (MRPHY soft-PCS, dynamic reconfiguration controller, Altera MDIO, SFP on eth2). Selected with `CUSTOM_LINUX_DTS_FILE` in `kas/machine.yml`.
- `recipes-kernel/linux/linux-socfpga-lts/patches/` - MRPHY soft-PCS, latency registers and dynamic reconfiguration, Altera MDIO driver, 2500BASE-X sub-rate advertisement, 1G CRC workaround and the NAPI TX timeout fix.
- `recipes-kernel/linux/linux-socfpga-lts/configs/tsn_sgmii.scc` - netfilter, Altera I2C/MDIO, SFP and MRPHY kernel options.
- `recipes-connectivity/tsn-ref-sw/` - Config-3 shell and gPTP configurations for the TSN reference software.
- `recipes-apps/tsn-delay-config/` - MRPHY delay configuration utility installed to `/home/root`.
