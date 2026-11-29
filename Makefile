ASM := nasm
ASM_FLAGS := -f elf64 -I src/ -F dwarf -g
LD := ld

SRC_DIR := src
BUILD_DIR := build
TARGET := $(BUILD_DIR)/quadfuck

SRC := $(wildcard $(SRC_DIR)/*.asm)
OBJ := $(patsubst $(SRC_DIR)/%.asm, $(BUILD_DIR)/%.o, $(SRC))

all: clean build

build: $(OBJ)
	@mkdir -p $(BUILD_DIR)
	$(LD) $(OBJ) -o $(TARGET)

$(BUILD_DIR)/%.o: $(SRC_DIR)/%.asm
	@mkdir -p $(BUILD_DIR)
	$(ASM) $(ASM_FLAGS) $< -o $@

clean:
	rm -rf $(BUILD_DIR)

.PHONY: all build clean
