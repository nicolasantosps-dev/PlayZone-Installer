TITLE := PlayZone Installer
VERSION := 01.00
TITLE_ID := PZIN00001
CONTENT_ID := IV0000-PZIN00001_00-PLAYZONEINST0001

TOOLCHAIN := $(OO_PS4_TOOLCHAIN)
BIN := $(TOOLCHAIN)/bin/linux

CXX := clang++
LD := ld.lld

CXXFLAGS := --target=x86_64-pc-freebsd12-elf \
    -isysroot $(TOOLCHAIN) \
    -I$(TOOLCHAIN)/include \
    -I$(TOOLCHAIN)/include/c++/v1 \
    -O2 -fPIC -std=c++17

LIBS := -lc -lkernel -lc++ -lSceNet

all: $(CONTENT_ID).pkg

main.o: source/main.cpp
	$(CXX) $(CXXFLAGS) -c $< -o $@

installer.elf: main.o
	$(LD) -m elf_x86_64 \
	-pie --script $(TOOLCHAIN)/link.x \
	-L$(TOOLCHAIN)/lib \
	$(TOOLCHAIN)/lib/crt1.o \
	main.o $(LIBS) -o $@

eboot.bin: installer.elf
	$(BIN)/create-fself \
	-in=installer.elf \
	-out=installer.oelf \
	-eboot=eboot.bin \
	-paid=0x3800000000000011

sce_sys/param.sfo:
	mkdir -p sce_sys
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

pkg.gp4: eboot.bin sce_sys/param.sfo
	$(BIN)/create-gp4 -out $@ --content-id=$(CONTENT_ID) --files "$^"

$(CONTENT_ID).pkg: pkg.gp4
	$(BIN)/PkgTool.Core pkg_build $< .

clean:
	rm -f main.o installer.elf installer.oelf eboot.bin pkg.gp4 *.pkg sce_sys/param.sfo

.PHONY: all clean
