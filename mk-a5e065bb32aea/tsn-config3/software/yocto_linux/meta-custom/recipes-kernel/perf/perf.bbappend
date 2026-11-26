# Fix for perf build on arm64 with Linux 6.18+
# Upstream fix: https://github.com/openembedded/openembedded-core/commit/7e24a0e9dd75070bff0c11c4db47a30b71afaa94
#
# Kernel commit bfb713ea53c7 ("perf tools: Fix arm64 build by generating unistd_64.h")
# introduces a new dependency on include/uapi/asm-generic source files for arm64.
#
# Build fails with:
# scripts/Makefile.asm-headers:33: include/uapi/asm-generic/Kbuild: No such file or directory
# make[4]: *** No rule to make target 'include/uapi/asm-generic/Kbuild'.  Stop.

PERF_SRC:append = " \
    include/uapi/asm-generic/Kbuild \
"
# libbpf enables -Werror; EXTRA_CFLAGS from perf does not always reach it
do_configure:append() {
    for f in \
        "${S}/tools/lib/bpf/Makefile" \
        "${S}/libbpf/Makefile" \
        "${S}/tools/perf/Makefile.config"
    do
        if [ -f "$f" ]; then
            sed -i -e 's/-Werror(=discarded-qualifiers)\?//g' \
                   -e 's/-Werror//g' "$f"
        fi
    done
}

# perf's own tools/perf/Makefile does its OWN internal parallelism
# auto-detection ("JOBS := $(shell getconf _NPROCESSORS_ONLN ...)") and is
# NOT controlled by bitbake's PARALLEL_MAKE/BB_NUMBER_THREADS at all.
# OE already works around this the same way for do_configure; extend it to
# do_compile so perf builds single-threaded internally.
EXTRA_OEMAKE:append:task-compile = " JOBS=1"

# The kernel's execve() enforces a hard per-argument cap, MAX_ARG_STRLEN
# (linux/binfmts.h: PAGE_SIZE*32 = 131072 bytes on this host), completely
# separate from the 2MB total ARG_MAX. perf's tools/build "if_changed" rule
# (tools/build/Build.include) runs the linker as one `sh -c "<whole cmd>"`
# argument, and cmd_ld_multi inlines every input object with its FULL path.
# Because EXTRA_OEMAKE sets O=${B} (an absolute path), that path -- 232 chars
# on this unusually deep checkout -- is repeated once per object file (572
# times for perf-in.o), producing a single ~143KB shell argument that exceeds
# MAX_ARG_STRLEN and fails with a misleading "Argument list too long" (E2BIG),
# independent of memory pressure or parallelism. Override O to a short
# relative path (the task already runs with cwd=${S}, and ${B} == ${S} for
# this recipe) so object paths stay short and the command fits under the cap.
EXTRA_OEMAKE:append = " O=."
