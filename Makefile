# ==============================================================================
# Assembly-UI-Gallery - Makefile
#
# Interactive widget & framework showcase built in pure x86_64 GNU assembly
# powered by the assembly-ui framework (../assembly-ui).
# ==============================================================================
VERSION ?= 0.1.0-alpha.2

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

APPIMAGETOOL ?= appimagetool
APPIMAGE_RUNTIME_DIR ?=
APPIMAGE_RUNTIME ?= $(if $(APPIMAGE_RUNTIME_DIR),$(APPIMAGE_RUNTIME_DIR)/runtime-$(ARCH),)
APPIMAGE_RUNTIME_FLAG := $(if $(APPIMAGE_RUNTIME),--runtime-file $(APPIMAGE_RUNTIME),)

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

appimage: $(TARGET)
	mkdir -p dist/AppDir-$(ARCH)/usr/bin \
		dist/AppDir-$(ARCH)/usr/share/applications \
		dist/AppDir-$(ARCH)/usr/share/icons/hicolor/256x256/apps \
		dist/AppDir-$(ARCH)/usr/share/icons/hicolor/scalable/apps
	cp $(TARGET) dist/AppDir-$(ARCH)/usr/bin/assembly-ui-gallery
	chmod 0755 dist/AppDir-$(ARCH)/usr/bin/assembly-ui-gallery
	ln -snf usr/bin/assembly-ui-gallery dist/AppDir-$(ARCH)/AppRun
	cp assets/assembly-ui-gallery.desktop dist/AppDir-$(ARCH)/assembly-ui-gallery.desktop
	cp assets/assembly-ui-gallery.desktop dist/AppDir-$(ARCH)/usr/share/applications/assembly-ui-gallery.desktop
	cp assets/assembly-ui-gallery.png dist/AppDir-$(ARCH)/assembly-ui-gallery.png
	cp assets/assembly-ui-gallery.png dist/AppDir-$(ARCH)/usr/share/icons/hicolor/256x256/apps/assembly-ui-gallery.png
	cp assets/assembly-ui-gallery.svg dist/AppDir-$(ARCH)/assembly-ui-gallery.svg
	cp assets/assembly-ui-gallery.svg dist/AppDir-$(ARCH)/usr/share/icons/hicolor/scalable/apps/assembly-ui-gallery.svg
	ln -snf assembly-ui-gallery.png dist/AppDir-$(ARCH)/.DirIcon
	ARCH=$(ARCH) $(APPIMAGETOOL) --no-appstream $(APPIMAGE_RUNTIME_FLAG) dist/AppDir-$(ARCH) dist/$(PKG_NAME).AppImage
	chmod 0755 dist/$(PKG_NAME).AppImage
	rm -rf dist/AppDir-$(ARCH)
	cd dist && find . -maxdepth 1 -type f ! -name 'SHA256SUMS.txt' -printf '%P\n' | sort | xargs sha256sum > SHA256SUMS.txt

clean:
	rm -rf build *.o $(TARGET) *.ppm *.png dist

FORCE:

.PHONY: all dump release appimage clean FORCE
