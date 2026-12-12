BUILD_DIR ?= build
SIMULATOR := $(BUILD_DIR)/soc_sim
FIRMWARE_ELF := $(BUILD_DIR)/hello.elf
FIRMWARE_BIN := $(BUILD_DIR)/hello.bin

SYSTEMC_HOME ?= /opt/systemc
RISCV_PREFIX ?= riscv64-unknown-elf-
RISCV_CC := $(RISCV_PREFIX)gcc
RISCV_OBJCOPY := $(RISCV_PREFIX)objcopy

SIM_SOURCES := src_rv32i/main_vp/sc_main.cpp src_rv32i/core/iss.cpp
SIM_HEADERS := $(wildcard src_rv32i/bus/*.h src_rv32i/core/*.h \
	src_rv32i/memory/*.h src_rv32i/uart/*.h src_rv32i/utils/*.h)
FIRMWARE_SOURCES := fw/fw_rv32i/crt0.S dummy_main.c
LINKER_SCRIPT := fw/fw_rv32i/linker.ld

.PHONY: all simulator firmware run clean

all: simulator firmware

simulator: $(SIMULATOR)

firmware: $(FIRMWARE_BIN)

$(BUILD_DIR):
	mkdir -p $@

$(SIMULATOR): $(SIM_SOURCES) $(SIM_HEADERS) | $(BUILD_DIR)
	$(CXX) -std=c++17 -Isrc_rv32i -I$(SYSTEMC_HOME)/include $(SIM_SOURCES) \
		-L$(SYSTEMC_HOME)/lib -Wl,-rpath,$(SYSTEMC_HOME)/lib \
		-lsystemc -o $@

$(FIRMWARE_ELF): $(FIRMWARE_SOURCES) $(LINKER_SCRIPT) | $(BUILD_DIR)
	$(RISCV_CC) -march=rv32i -mabi=ilp32 -ffreestanding -fno-builtin \
		-nostdlib -nostartfiles -Wl,-T,$(LINKER_SCRIPT) -Wl,-e,_start \
		-Wl,--build-id=none $(FIRMWARE_SOURCES) -o $@

$(FIRMWARE_BIN): $(FIRMWARE_ELF)
	$(RISCV_OBJCOPY) -O binary $< $@

run: all
	./$(SIMULATOR)

clean:
	rm -rf $(BUILD_DIR)
	rm -f fw/hello.bin
