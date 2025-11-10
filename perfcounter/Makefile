.PHONY: all run clean

include ../../../mk/toolchain.mk

# new
EMU ?= ../../../build/rv32emu
LINKER_SCRIPT = linker.ld


CFLAGS = -march=rv32i_zicsr_zifencei -mabi=ilp32 -O2 -Wall
AFLAGS = -march=rv32izicsr # new

# linker.ld <- gcc
LDFLAGS = -T $(LINKER_SCRIPT)

# .elf file
BIN = perfcount.elf

# OBJS add 'start.o'
OBJS = \
    start.o \
    getcycles.o \
    getinstret.o \
	sparkle.o \
    sparkle_optimized.o \
    main.o

all: $(BIN)

# To build .elf file from linker.ld & start.S
$(BIN): $(OBJS) $(LINKER_SCRIPT)
	$(CROSS_COMPILE)ld $(LDFLAGS) -o $@ $(OBJS)

# new
%.o: %.S
	$(CROSS_COMPILE)gcc $(AFLAGS) -c -o $@ $<

%.o: %.c
	$(CROSS_COMPILE)gcc $(CFLAGS) -c -o $@ $<

# add `make run`
run: $(BIN)
	@test -f $(EMU) || \
	(echo "Error: $(EMU) not found" && exit 1)
	@grep -q "ENABLE_ELF_LOADER=1" ../../../build/.config || \
	(echo "Error: ENABLE_ELF_LOADER=1 not set" && exit 1)
	@grep -q "ENABLE_SYSTEM=1" ../../../build/.config || \
	(echo "Error: ENABLE_SYSTEM=1 not set" && exit 1)
	$(EMU) $<

clean:
	$(RM) $(BIN) $(OBJS)
