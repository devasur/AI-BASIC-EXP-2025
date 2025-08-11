# Makefile for BASIC interpreter in x86-64 assembly

AS = nasm
ASFLAGS = -f elf64 -g -F dwarf
LD = ld
LDFLAGS = -dynamic-linker /lib64/ld-linux-x86-64.so.2

SRCS = basic.asm
OBJS = $(SRCS:.asm=.o)
TARGET = basic

all: $(TARGET)

$(TARGET): $(OBJS)
	$(LD) $(LDFLAGS) -o $@ $^ -lc

%.o: %.asm
	$(AS) $(ASFLAGS) -o $@ $<

clean:
	rm -f $(OBJS) $(TARGET)

run: $(TARGET)
	./$(TARGET)

test: $(TARGET)
	@echo "Running test programs..."
	@echo "10 PRINT \"Hello, World!\"" | ./$(TARGET)
	@echo "Test completed."

.PHONY: all clean run test