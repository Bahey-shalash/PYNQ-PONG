# Makefile for PNG to VHDL Sprite Converter
# Builds C shared library and provides targets for running the GUI

CC = gcc
CFLAGS = -Wall -Wextra -O2 -fPIC
LDFLAGS = -shared
PYTHON = ./.venv/bin/python

# Detect OS for library extension
UNAME_S := $(shell uname -s)
ifeq ($(UNAME_S),Darwin)
    LIB_EXT = dylib
    LDFLAGS += -dynamiclib
else
    LIB_EXT = so
endif

LIB_NAME = libsprite_converter.$(LIB_EXT)

# Default target
all: $(LIB_NAME)

# Build shared library
$(LIB_NAME): sprite_converter.c
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $<

# Build test executable
test_converter: sprite_converter.c
	$(CC) $(CFLAGS) -DTEST_MAIN -o $@ $< -lm

# Run the GUI
run: $(LIB_NAME)
	$(PYTHON) sprite_gui.py

# Run GUI without C library (Python fallback only)
run-python:
	$(PYTHON) sprite_gui.py

# Install Python dependencies
deps:
	pip install Pillow

# Clean build artifacts
clean:
	rm -f $(LIB_NAME) test_converter *.o

# Help
help:
	@echo "PNG to VHDL Sprite Converter"
	@echo ""
	@echo "Targets:"
	@echo "  all          - Build the C shared library (default)"
	@echo "  run          - Build library and run GUI"
	@echo "  run-python   - Run GUI with Python fallback (no C library needed)"
	@echo "  deps         - Install Python dependencies (Pillow)"
	@echo "  test_converter - Build standalone test executable"
	@echo "  clean        - Remove build artifacts"
	@echo "  help         - Show this help message"
	@echo ""
	@echo "Requirements:"
	@echo "  - GCC compiler"
	@echo "  - Python 3 with tkinter"
	@echo "  - Pillow (pip install Pillow)"
	@echo ""
	@echo "Usage:"
	@echo "  make deps    # Install Python dependencies"
	@echo "  make run     # Build and run the GUI"

.PHONY: all run run-python deps clean help
