# HPS with Multi-rate Ethernet PHY (TSN Config-3) System Example Design for Agilex 5 FPGA E-Series 065B Modular Development Kit

This design is based on the Agilex 5 SoC Golden Hardware Reference Design (GHRD) and is part of the Golden System Reference Design (GSRD). It adds a subsystem with a Multi-rate Ethernet PHY that covers the Hardware features specific to the TSN-SGMII XCVR.

## Description

The default design (`src/3x2.5G` + `syn/3x2.5G`) demonstrates 3x2.5G ports connected to the HPS:

* Enables the data path between **HPS <-> XGMAC <-> MR PHY (Direct mode) <-> Marvell PHY** running at a 2.5G rate.
* Showcases dynamic reconfiguration, allowing runtime switching between Ethernet rates without system downtime.
  * **Port 0:** Precision Time Protocol (PTP) functionality (2.5G/1G).
  * **Port 1:** Non-PTP port with expanded multi-rate support (2.5G/1G/100M/10M).
  * **Port 2:** Small Form-factor Pluggable (SFP) operation with PTP enabled. Port 2 does not support dynamic reconfiguration.
* Enables the **Deterministic Latency (DL)** feature of the MR PHY IP and the CSR interface with the HPS Lightweight Bridge to convey the Soft PCS, Hard PCS, and PMA delays for both RX and TX directions.
* Uses a **GMII (8-bit) interface** for TSN-enabled Ethernet data transfers between the XGMAC and the external PHY.

## Project Details

- **Family**: Agilex 5 E-Series
- **Quartus Version**: 26.3
- **Development Kit**: Agilex 5 FPGA and SoC E-Series 065B Modular Development Kit MK-A5E065BB32AEA
- **Device Part**: A5ED065BB32AE4S
- **Category**: HPS, Ethernet
- **Source**: Quartus Prime Pro
- **URL**: https://github.com/altera-fpga/agilex5-ed-tsn-sgmii
- **Design Package**: mk-a5e065bb32aea-tsn-config3-3x2.5g.zip

## Directory Structure

```text
tsn-config3/
|--- Makefile                      Top-level GSRD 2.0 build
|--- project_config.mk             Design variant, revision and make stem
|--- swbuild_config.mk             Yocto software build / install targets
|--- src/
|    |--- 3x2.5G/                  RTL, custom IP, qsys_top, fabric, HPS, PHY mgmt
|--- sim/                          Simulation testbench (internal)
|--- syn/
|    |--- 3x2.5G/                  Quartus project (Makefile, top.qpf/qsf, SDC; built by CI)
|--- software/
     |--- yocto_linux/             KAS based Yocto Linux build (meta-custom layer)
```

Additional design variants (`a5e065bb32aes1_*`) live under the repository-root `other_configs/` directory.

The design variant compiled by the Makefile is selected with `DESIGN_DIR_NAME` in `project_config.mk` (default `syn/3x2.5G`). Quartus stages (`help` / `clean` / `synth` / `compile` / `all` / `asm`) are run from that folder's Makefile, same pattern as TSE `synth/` and PCIe RP `syn/`.

## Hardware build

From **this directory**, with Quartus Prime Pro on `PATH`:

```bash
make mk-a5e065bb32aea-tsn-config3-3x2.5g-build
```

This runs `make -C syn/3x2.5G all` (revision `top`) and copies the SOF and reports to `output_files/baseline_a55.*`.

Direct syn targets from the design folder:

```bash
cd syn/3x2.5G
make help
make synth      # synthesis only
make compile    # compile flow
make all        # compile + assembler
make clean
```

To also generate the core RBF used by the Yocto build:

```bash
make mk-a5e065bb32aea-tsn-config3-3x2.5g-install-core-rbf
```

## Software build

```bash
make mk-a5e065bb32aea-tsn-config3-3x2.5g-software-yocto_linux_sd-build-sw
```

This generates `output_files/baseline_a55.core.rbf` from the SOF and runs `software/yocto_linux/build.sh <core.rbf> sd`. Refer to the [Yocto Linux README](software/yocto_linux/README.md) for details.

To build hardware and software in one step:

```bash
make mk-a5e065bb32aea-tsn-config3-3x2.5g-all
```

Run `make help` for the full list of targets.

## Software projects

| Project | Description |
|---------|-------------|
| [Yocto Linux](software/yocto_linux/README.md) | Linux BSP build and boot |
