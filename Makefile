# -----------------------------------------------------------------------------
# This Makefile is made as a way to assemble the .ko file from a given package
# NOTE PKG_NAME can be found in Cargo.toml (usually right at the top)
#
# Inside Cargo.toml
# [package]
# #       vvv this is your PKG_NAME
# name = "..."
# version = "..."
# edition = "..."
#
# To build
# 1. Put this Makefile inside of a package that is inteded to result in a .ko
# 2. Run ```make kmod ```
#
# To load
# 1. Run ```kldload ./target/bsd.kmod/${PKG_NAME}.ko ```
#
# To unload
# 1. Run ```kldunload ${PKG_NAME}```
# -----------------------------------------------------------------------------



# --- Package info ------------------------------------------------------------

# To retrieve package name
# metadata["packages"]["Cargo.toml"]["name"]
PKG_NAME != cargo metadata --no-deps --format-version 1 \
			| jq -r ' \
				.packages[] \
				| select(.manifest_path == "${.CURDIR}/Cargo.toml") \
				| .name \
			'

.if empty(PKG_NAME)
.error Failed to determine PKG_NAME from Cargo.toml / cargo metadata
.endif

KMOD         ?= ${PKG_NAME}
RUSTOBJ       = ${PKG_NAME}.o
MODEVENT_FN_NAME ?= modevent
KMOD_OUT_DIR ?= target/bsd.kmod

# --- Locate the kdev crate  --------------------------------------------------

KDEV_DEP   ?= fbsd-kdev
KDEV_CACHE  = target/.kdev-dir
KMOD_FNAME  = rust_kmod.mk

# To retrieve location of the package directory
# metadata["packages"]["kdev"]["manifest_path"].replace("/Cargo.toml", "")
KDEV_DIR != cargo metadata --format-version 1	\
			| jq -r '							\
				.packages[] 					\
				| select(.name == "${KDEV_DEP}")\
				| .manifest_path 				\
				| sub("/Cargo.toml"; "")		\
			'

.if empty(KDEV_DIR)
.error Make sure ${KDEV_DEP} is a dependency and KDEV_DEP matches the crate name
.endif

# --- Pull in kdev's C pieces -------------------------------------------------

.include "${KDEV_DIR}/${KMOD_FNAME}"

# --- Cargo config (copied from kdev source if missing) -----------------------

.cargo/config.toml: ${KDEV_DIR}/.cargo_copy/config.toml
	@mkdir -p ${.TARGET:H}
	cp ${.ALLSRC} ${.TARGET}

# --- Rust object -------------------------------------------------------------

RUSTFLAGS_OBJ = -C force-unwind-tables=no

# `touch` forces cargo to re-run rustc, otherwise --emit may be skipped
# when cargo thinks nothing changed and the .o never gets written.
${RUSTOBJ}: src/lib.rs Cargo.toml .cargo/config.toml
	touch src/lib.rs
	cargo rustc --release --crate-type=staticlib -- \
		--emit=obj=${.OBJDIR}/${.TARGET} ${RUSTFLAGS_OBJ}
	@nm -g --defined-only ${.OBJDIR}/${.TARGET} | grep -q -w "${MODEVENT_FN_NAME}" || { \
		echo "Make sure a fn named '${MODEVENT_FN_NAME}' exists and is" \
		     "marked 'pub' + 'extern \"Rust\"' + 'no_mangle'"; \
		exit 1; }

OBJS       += ${RUSTOBJ}
CLEANFILES += ${KDEV_CACHE} ${RUSTOBJ} .depend.*

.include <bsd.kmod.mk>

# --- Extra targets -----------------------------------------------------------

.PHONY: kmod load

SUDO ?= sudo

kmod:
	@${.MAKE} clean
	@${.MAKE} ${KMOD}.ko
	@mkdir -p ${KMOD_OUT_DIR}
	@cp ${.OBJDIR}/${KMOD}.ko ${KMOD_OUT_DIR}/
	@${.MAKE} clean
