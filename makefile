# Makefile for building and flashing an AVR ATmega328P using usbasp
# Usage: make            # builds .hex
#        make flash      # flashes using avrdude (usbasp)
#        make clean

MCU      = attiny2313a
F_CPU    = 16000000UL
TARGET   = blink
BUILD_DIR = build
SRCS     := $(wildcard *.cpp *.c logger/*.c logger/*.cpp)
# build object list for both .c and .cpp sources
OBJ      := $(patsubst %.c,$(BUILD_DIR)/obj/%.o,$(filter %.c,$(SRCS))) \
		   $(patsubst %.cpp,$(BUILD_DIR)/obj/%.o,$(filter %.cpp,$(SRCS)))
ELF      = $(BUILD_DIR)/$(TARGET).elf
ELF_STRIP = $(BUILD_DIR)/$(TARGET)_strip.elf
HEX      = $(BUILD_DIR)/$(TARGET).hex

CC       = avr-gcc
CCPP     = avr-g++
LD 	 	= avr-ld
OBJCOPY  = avr-objcopy
STRIP	= avr-strip
OBJDUMP  = avr-objdump
SIZE     = avr-size
AVRDUDE  = avrdude

# Programmer settings (usbasp is common for ATmega328P)
PROGRAMMER = usbasp
PORT       = usb

# Extra flags to pass to avrdude (use this to add '-B <value>' to slow SCK,
# or other flags). Example: make flash AVRDUDE_FLAGS="-B 100"
AVRDUDE_FLAGS ?="-B 125"

# Compiler flags
C_FLAGS   = -mmcu=$(MCU) -DF_CPU=$(F_CPU) -Os -Wall -Wextra  -ffunction-sections -fdata-sections
C_ONLY_FLAGS = -std=c11
CPP_FLAGS = -fno-exceptions -fno-rtti -std=c++20
LD_FLAGS  = -Wl,--gc-sections -Wl,-Map,$(BUILD_DIR)/$(TARGET).map -Wl,-T,logger/logger.ld

# Include paths (space-separated directories). Example:
#   make INCLUDE_PATHS="include lib/includes"
INCLUDE_PATHS ?= library
INCFLAGS = $(foreach d,$(INCLUDE_PATHS),-I$(d))


.PHONY: clean flash disasm

all: $(HEX) size disasm

$(ELF_STRIP): $(ELF)
	$(OBJCOPY) --strip-debug --remove-section .logger_msg_section $< $@
	$(OBJCOPY) --only-section .logger_msg_section -O binary $< $(BUILD_DIR)/logger_msg_section.bin
# 	$(STRIP) $^ -o $@

$(ELF): $(OBJ)
# 	@mkdir -p $(dir $@)
	$(CCPP) $(C_FLAGS) $(CPP_FLAGS) $(LD_FLAGS)  -o $@ $^
	$(STRIP) $@

$(BUILD_DIR)/obj/%.o: %.c
# 	@mkdir -p $(dir $@)
	$(CC) $(C_FLAGS) $(INCFLAGS) $(C_ONLY_FLAGS) -c -o $@ $<

$(BUILD_DIR)/obj/%.o: %.cpp
# 	@mkdir -p $(dir $@)
	$(CCPP) $(C_FLAGS) $(INCFLAGS) $(CPP_FLAGS) -c -o $@ $<

$(HEX): $(ELF_STRIP)
# 	@mkdir -p $(dir $@)
	$(OBJCOPY) -O ihex -R .eeprom $< $@
	@$(OBJCOPY) -O binary -j .eeprom $< $(BUILD_DIR)/$(TARGET).eeprom

size: $(ELF_STRIP)
	$(SIZE) -A $<

disasm: $(ELF_STRIP)
	$(OBJDUMP) -d -S $(ELF) > $(BUILD_DIR)/$(TARGET).lss

flash: $(HEX)
	$(AVRDUDE) -c $(PROGRAMMER) -p $(MCU) -P $(PORT) $(AVRDUDE_FLAGS) -U flash:w:$(HEX):i

clean:
	del build\*.* /Q
	del build\obj\*.* /Q