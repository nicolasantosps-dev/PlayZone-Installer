TITLE := PlayZone Installer
VERSION := 01.00
TITLE_ID := PZIN00001
CONTENT_ID := IV0000-PZIN00001_00-PLAYZONEINST0001

TOOLCHAIN := $(OO_PS4_TOOLCHAIN)
BIN := $(TOOLCHAIN)/bin/linux

CXX := clang++
LD := ld.lld

BUILD := build
OBJ := $(BUILD)/main.o

LIBS := -lc -lkernel -lc++ -lSceNet

CXXFLAGS := --target=x86_64-pc-freebsd12-elf \
	-fPIC -funwind-tables -c \
	-isysroot $(TOOLCHAIN) \
	-isystem $(TOOLCHAIN)/include \
	-isystem $(TOOLCHAIN)/include/c++/v1

LDFLAGS := -m elf_x86_64 -pie \
	--script $(TOOLCHAIN)/link.x \
	--eh-frame-hdr \
	-L$(TOOLCHAIN)/lib \
	$(LIBS) $(TOOLCHAIN)/lib/crt1.o

all: $(CONTENT_ID).pkg

$(BUILD):
	mkdir -p $(BUILD)

$(OBJ): source/main.cpp | $(BUILD)
	$(CXX) $(CXXFLAGS) -o $@ $<

eboot.bin: $(OBJ)
	$(LD) $(OBJ) -o $(BUILD)/installer.elf $(LDFLAGS)
	$(BIN)/create-fself -in=$(BUILD)/installer.elf -out=$(BUILD)/installer.oelf --eboot "$@" --paid 0x3800000000000011

sce_sys:
	mkdir -p sce_sys

sce_sys/icon0.png: icon0.png | sce_sys
	cp $< $@

sce_sys/param.sfo: | sce_sys
	$(BIN)/PkgTool.Core sfo_new $@
	$(BIN)/PkgTool.Core sfo_setentry $@ APP_TYPE --type Integer --maxsize 4 --value 1
	$(BIN)/PkgTool.Core sfo_setentry $@ APP_VER --type Utf8 --maxsize 8 --value '$(VERSION)'
	$(BIN)/PkgTool.Core sfo_setentry $@ CATEGORY --type Utf8 --maxsize 4 --value 'gd'
	$(BIN)/PkgTool.Core sfo_setentry $@ CONTENT_ID --type Utf8 --maxsize 48 --value '$(CONTENT_ID)'
	$(BIN)/PkgTool.Core sfo_setentry $@ TITLE --type Utf8 --maxsize 128 --value '$(TITLE)'
	$(BIN)/PkgTool.Core sfo_setentry $@ TITLE_ID --type Utf8 --maxsize 12 --value '$(TITLE_ID)'
	$(BIN)/PkgTool.Core sfo_setentry $@ VERSION --type Utf8 --maxsize 8 --value '$(VERSION)'
	$(BIN)/PkgTool.Core sfo_setentry $@ ATTRIBUTE --type Integer --maxsize 4 --value 0
	$(BIN)/PkgTool.Core sfo_setentry $@ DOWNLOAD_DATA_SIZE --type Integer --maxsize 4 --value 0
	$(BIN)/PkgTool.Core sfo_setentry $@ SYSTEM_VER --type Integer --maxsize 4 --value 0

pkg.gp4: eboot.bin sce_sys/param.sfo sce_sys/icon0.png
	$(BIN)/create-gp4 -out $@ --content-id=$(CONTENT_ID) --files "$^"

$(CONTENT_ID).pkg: pkg.gp4
	$(BIN)/PkgTool.Core pkg_build $< .

clean:
	rm -rf $(BUILD) eboot.bin pkg.gp4 *.pkg sce_sys/param.sfo sce_sys/icon0.png

.PHONY: all clean
