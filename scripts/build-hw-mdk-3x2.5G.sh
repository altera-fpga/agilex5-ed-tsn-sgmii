#!/bin/sh
set -ex

QUARTUS_VERSION=acds/26.3
QUARTUS_VERSION_N=acds/26.1.1
TSN_DIR="mk-a5e065bb32aea/tsn-config3"
DESIGN_DIR="syn/3x2.5G"
MAKE_STEM="mk-a5e065bb32aea-tsn-config3-3x2.5g"
REVISION="baseline_a55"
OUT="$DESIGN_DIR/output_files"

if [ -n "${BUILD_PATH:-}" ]; then
    arc shell $QUARTUS_VERSION -- "quartus_sh --version" | awk -F',' '/entering shell with resources/ {gsub(/^[ \t]+|[ \t]+$/, "", $2); print $2}'  > "$BUILD_PATH/quartus_info"
fi

echo "Building TSN Config-3 HW ($MAKE_STEM)"
cd "$TSN_DIR"

# Build the SOF and its core RBF through the top-level Makefile.
arc shell $QUARTUS_VERSION -- "make ${MAKE_STEM}-build"
arc shell $QUARTUS_VERSION -- "make ${MAKE_STEM}-install-core-rbf"

# Keep the names consumed by the GitHub hardware workflow.
if [ ! -f "$OUT/top.sof" ]; then
    echo "ERROR: $OUT/top.sof not found"
    ls -l "$OUT" output_files || true
    exit 1
fi

if [ -f "output_files/${REVISION}.core.rbf" ]; then
    cp -f "output_files/${REVISION}.core.rbf" "$OUT/mdk_3x2.5G.core.rbf"
elif [ -f install/binaries/ghrd.core.rbf ]; then
    cp -f install/binaries/ghrd.core.rbf "$OUT/mdk_3x2.5G.core.rbf"
else
    echo "ERROR: core RBF not found"
    ls -l output_files/ install/binaries/ || true
    exit 1
fi

# An HPS RBF requires the SPL hex. It comes from a prior software publish or
# local Yocto deploy; it is not a checked-in hardware input.
HEX_PATH=""
for cand in \
    "${BUILD_PATH:+$BUILD_PATH/../latest/sw/u-boot-spl-dtb.hex}" \
    "/nfs/site/disks/pac_release_1/github/psgpac/sed/build/nightly/tsn-cfg3/agx5/sm72/mdk/3x2.5g/latest/sw/u-boot-spl-dtb.hex" \
    "software/yocto_linux/build/tmp/deploy/images/agilex5e/u-boot-spl-dtb.hex"
do
    [ -n "$cand" ] && [ -f "$cand" ] || continue
    HEX_PATH="$(readlink -f "$cand")"
    break
done

if [ -n "$HEX_PATH" ]; then
    echo "Generating top_hps.sof / mdk_3x2.5G.hps.rbf with SPL hex: $HEX_PATH"
    arc shell $QUARTUS_VERSION -- "quartus_pfg -c -o hps_path=$HEX_PATH ./$OUT/top.sof ./$OUT/top_hps.sof"
    arc shell $QUARTUS_VERSION -- "quartus_pfg -c -o hps=on ./$OUT/top_hps.sof ./$OUT/mdk_3x2.5G.rbf"
else
    echo "WARNING: No u-boot-spl-dtb.hex found; top_hps.sof / mdk_3x2.5G.hps.rbf will not be generated."
    echo "The software workflow generates the HPS RBF after it publishes the SPL hex."
fi

ls -l "$OUT"/*.sof "$OUT"/*.rbf || true
