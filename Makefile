# ==============================================================================
# Assembly-UI-Gallery - Makefile
#
# Interactive widget & framework showcase built in pure x86_64 GNU assembly
# powered by the assembly-ui framework (../assembly-ui).
# ==============================================================================
VERSION ?= 0.1.0-alpha.1

HOST_ARCH := $(shell uname -m)
ARCH ?= $(HOST_ARCH)
ifeq ($(ARCH),arm64)
  ARCH := aarch64
endif

OS ?= linux

PKG_NAME := assembly-ui-gallery-v$(VERSION)-$(OS)-$(ARCH)

UI_DIR ?= ../assembly-ui
UI_LIB := $(UI_DIR)/build/$(ARCH)/$(OS)/libassembly-ui.a
UI_DEFS := $(UI_DIR)/src/include/ui_defs.inc
UI_WIDGETS := $(UI_DIR)/src/include/ui_widgets.inc
BUILD_DIR := build/$(ARCH)

AS    ?= as
LD    ?= ld
AR    ?= ar
STRIP ?= strip

TARGET   := gallery
DIST_BIN := assembly-ui-gallery

SRC := gallery.s
OBJ := $(BUILD_DIR)/gallery.o

all: $(TARGET)

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(UI_LIB): FORCE
	$(MAKE) -C $(UI_DIR) ARCH=$(ARCH) OS=$(OS) AS=$(AS) LD=$(LD) AR=$(AR) STRIP=$(STRIP) lib

$(OBJ): $(SRC) $(UI_DEFS) $(UI_WIDGETS) | $(BUILD_DIR)
	$(AS) -I $(UI_DIR) $< -o $@

$(TARGET): $(UI_LIB) $(OBJ)
	$(LD) $(OBJ) $(UI_LIB) -o $@
	$(STRIP) -s -R .comment -R .note $@

dump: $(TARGET)
	./$(TARGET) --dump preview_gallery.ppm

release: $(TARGET)
	mkdir -p dist/tmp-$(ARCH)
	cp $(TARGET) dist/$(DIST_BIN)
	cp $(TARGET) dist/tmp-$(ARCH)/$(DIST_BIN)
	tar -czvf dist/$(PKG_NAME).tar.gz -C dist/tmp-$(ARCH) $(DIST_BIN)
	rm -rf dist/tmp-$(ARCH)
	cd dist && find . -maxdepth 1 -type f ! -name 'SHA256SUMS.txt' -printf '%P\n' | sort | xargs sha256sum > SHA256SUMS.txt

clean:
	rm -rf build *.o $(TARGET) *.ppm *.png dist

FORCE:

.PHONY: all dump release clean FORCE
