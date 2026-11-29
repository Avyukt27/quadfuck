ASM := nasm
BASE_ASM_FLAGS := -f elf64 -I src/
DEBUG_ASM_FLAGS := $(BASE_ASM_FLAGS) -F dwarf -g
RELEASE_ASM_FLAGS := $(BASE_ASM_FLAGS)

LD := ld
DEBUG_LD_FLAGS :=
RELEASE_LD_FLAGS := -s --build-id=none

ASM_FLAGS := $(DEBUG_ASM_FLAGS)
LD_FLAGS := $(DEBUG_LD_FLAGS)

SRC_DIR := src
BUILD_DIR := build
TARGET := $(BUILD_DIR)/quadfuck
CHECKSUM := $(TARGET).sha256

SRC := $(wildcard $(SRC_DIR)/*.asm)
OBJ := $(patsubst $(SRC_DIR)/%.asm, $(BUILD_DIR)/%.o, $(SRC))

all: clean build

release: ASM_FLAGS := $(RELEASE_ASM_FLAGS)
release: LD_FLAGS := $(RELEASE_LD_FLAGS)
release: clean build

build: $(TARGET) $(CHECKSUM)

$(TARGET): $(OBJ)
	@mkdir -p $(BUILD_DIR)
	$(LD) $(OBJ) -o $(TARGET)

$(CHECKSUM): $(TARGET)
	cd $(BUILD_DIR) && sha256sum $(notdir $(TARGET)) > $(notdir $@)

$(BUILD_DIR)/%.o: $(SRC_DIR)/%.asm
	@mkdir -p $(BUILD_DIR)
	$(ASM) $(ASM_FLAGS) $< -o $@

verify: $(CHECKSUM)
	cd $(BUILD_DIR) && sha256sum -c $(notdir $<)

clean:
	rm -rf $(BUILD_DIR)

.PHONY: all release build clean verify
