SUMMARY = "TSN Config-3 MRPHY delay configuration utility"
DESCRIPTION = "Reads the MRPHY Soft PCS, Hard PCS and PMA delays and programs them for PTP on TSN Config-3."
LICENSE = "BSD-3-Clause"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/BSD-3-Clause;md5=550794465ba0ec5312d6919e203a55f9"

SRC_URI = "file://tsn-delay-config.c \
           file://README_tsn-delay-config"

S = "${UNPACKDIR}"

do_compile() {
    ${CC} ${CFLAGS} ${LDFLAGS} ${S}/tsn-delay-config.c -o ${B}/tsn-delay-config
}

do_install() {
    install -d ${D}/home/root
    install -m 0755 ${B}/tsn-delay-config ${D}/home/root/tsn-delay-config
    install -m 0644 ${S}/README_tsn-delay-config ${D}/home/root/README_tsn-delay-config
}

FILES:${PN} = "/home/root/tsn-delay-config \
               /home/root/README_tsn-delay-config"
