# Quartus project name (matches <DESIGN_DIR>/top.qpf)
PROJECT_NAME := top

# Design variant folder compiled by this Makefile (syn project)
DESIGN_DIR_NAME := syn/3x2.5G

# Quartus revision inside the design variant folder
DESIGN_REVISION := top

# Logical revision / artifact name used under output_files/ and install/.
# kas_build.sh stages the core RBF as ${REVISION_NAME}.core.rbf, which must
# match FPGA_RBF_FILE in software/yocto_linux/kas.yml.
REVISION_NAMES := \
	baseline_a55 \

# Define the base revision
BASE_REVISION := $(firstword $(REVISION_NAMES))

MAKE_STEM := mk-a5e065bb32aea-tsn-config3-3x2.5g
