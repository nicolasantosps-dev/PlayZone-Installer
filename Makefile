TITLE := PlayZone Installer
VERSION := 01.00
TITLE_ID := PZIN00001
CONTENT_ID := IV0000-PZIN00001_00-PLAYZONEINST0001

TOOLCHAIN := $(OO_PS4_TOOLCHAIN)

CXX := clang++
LD := ld.lld

TARGET := x86_64-pc-freebsd12-elf

CXXFLAGS := --target=$(TARGET) \
    -isysroot $(TOOLCHAIN) \
    -I$(TOOLCHAIN)/include \
    -I$(TOOLCHAIN)/include/c++/v1 \
    -O2 -fPIC -std=c++17

LIBS := -lc -lkernel -lc++ -lSceNet

all: eboot.bin

main.o: source/main.cpp
	$(CXX) $(CXXFLAGS) -c $< -o $@

installer.elf: main.o
	$(LD) -m elf_x86_64 \
	-pie --script $(TOOLCHAIN)/link.x \
	-L$(TOOLCHAIN)/lib \
	$(TOOLCHAIN)/lib/crt1.o \
	main.o $(LIBS) -o $@

eboot.bin: installer.elf
	$(TOOLCHAIN)/bin/linux/create-fself \
	-in=installer.elf \
	-out=installer.oelf \
	-eboot=eboot.bin \
	-paid=0x3800000000000011

clean:
	rm -f main.o installer.elf installer.oelf eboot.bin

.PHONY: all clean
