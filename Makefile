# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: 2026 linic <linic@hotmail.ca>

# glibc_c_utf8.tcz, the C.UTF-8 locale for Tiny Core 17.x x86.
#
# kit/ (tcz-kit) makes the extension, qemu-lab/ tests it in Tiny Core.
# Neither knows of the other: "What qemu-lab gets", below, is where they
# meet.
#
#   make            everything: fetch, compile the locale, package,
#                   check, test on an emulated 486, copy to
#                   release/VERSION/
#   make check      compile, package, static checks
#   make qemu-test  + the test in Tiny Core 17.1 on a 486
#   make help       every target, of both

include config.mk

KIT ?= kit
ifeq ($(wildcard $(KIT)/tcz.mk),)
$(error $(KIT)/tcz.mk is missing. Fetch the kit: git submodule update --init (README, "Building"))
endif
include $(KIT)/tcz.mk

# What qemu-lab gets: the folder of extensions that the kit made, their
# names, and what to make before a boot. It also takes the kernel, core.gz
# and official extensions that the kit downloaded, which deps-scan has
# just checked, so that nothing is downloaded twice.
QEMU_EXTENSIONS_DIR = $(OUT_DIR)
QEMU_EXTENSIONS     = $(EXTENSIONS)
QEMU_NEEDS          = check deps-scan tinycore
QEMU_TINYCORE       = $(TC_CACHE)
QEMU_LOCAL_DIRS     = $(TCZ_CACHE)
ifeq ($(wildcard qemu-lab/extensions.mk),)
$(error qemu-lab/ is missing. Fetch it: git submodule update --init (README, "Building"))
endif
include qemu-lab/extensions.mk

# Where the Dockerfile's export stage goes: /usr/lib/locale/C.utf8.
COMPILE_DIR = $(BUILD_DIR)/compile
LOCALE = usr/lib/locale/C.utf8

.PHONY: compile stage

# A file target: it runs again only when one of these changes. The
# kit's tcz-docker-export passes the kit's TC_IMAGE itself, so "make
# compare-bases" can do this again in another Tiny Core image, with
# BUILD_DIR=build/check, and compare.
compile: $(COMPILE_DIR)/$(LOCALE)/LC_CTYPE ## Compile the locale in a 32-bit Tiny Core, in Docker
$(COMPILE_DIR)/$(LOCALE)/LC_CTYPE: Dockerfile .dockerignore $(IMAGE_TCZ_FILES) | image-tcz
	$(TCZ_KIT)/bin/tcz-docker-export $(COMPILE_DIR) .

stage: compile ## Lay out the extension in build/stage/
	rm -rf $(STAGE_DIR)
	mkdir -p $(STAGE_DIR)/$(NAME)/$(dir $(LOCALE))
	cp -R $(COMPILE_DIR)/$(LOCALE) $(STAGE_DIR)/$(NAME)/$(LOCALE)
	install -D -m 644 info/COPYRIGHT $(STAGE_DIR)/$(NAME)/usr/local/share/doc/$(NAME)/COPYRIGHT
