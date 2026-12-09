# ========================
# Project configuration
# ========================
TARGET_BASE := main
CC  := gcc
CXX := g++
SRC_DIR := src
OBJ_BASE_DIR := obj
BIN_DIR := bin

# Add your custom libraries here (e.g., -lglfw3 -lbox2d)
CUSTOM_LIBS  :=
# Add your custom compiler flags here (e.g., -Wno-missing-field-initializers for using raymath.h in c++)
CUSTOM_FLAGS :=

# ========================
# Language standard selection
# ========================
C_STD   ?= c11   # C standard (c89, c99, c11, c17, c2x)
CXX_STD ?= c++17 # C++ standard (c++98, c++11, c++14, c++17, c++20, c++23)

# ========================
# Configurable compiler flags (true/false)
# ========================
WALL      := $(or $(WALL),true)   # Enable all common warnings (-Wall)
WERROR    := $(or $(WERROR),true) # Treat warnings as errors (-Werror)
WEXTRA    := $(or $(WEXTRA),true) # Enable extra warnings beyond -Wall (-Wextra)
WPEDANTIC := $(or $(WPEDANTIC),false) # Enforce strict ISO C/C++ compliance (-Wpedantic)
WSHADOW   := $(or $(WSHADOW),false) # Warn when a local variable shadows another variable (-Wshadow)

# Build the warning flags
WARNING_FLAGS := $(if $(filter true,$(WALL)),-Wall) \
                 $(if $(filter true,$(WERROR)),-Werror) \
                 $(if $(filter true,$(WEXTRA)),-Wextra) \
                 $(if $(filter true,$(WPEDANTIC)),-Wpedantic) \
                 $(if $(filter true,$(WSHADOW)),-Wshadow)

# Build the standard flags
STD_FLAGS := -std=$(C_STD)
CXX_STD_FLAGS := -std=$(CXX_STD)

# ========================
# OS detection
# ========================
ifeq ($(OS),Windows_NT)
    PLATFORM := Windows
else
    UNAME_S := $(shell uname -s)
    ifeq ($(UNAME_S),Linux)
        PLATFORM := Linux
    else ifeq ($(UNAME_S),Darwin)
        PLATFORM := macOS
    else
        PLATFORM := Unknown
    endif
endif
ifeq ($(PLATFORM),Unknown)
$(error Unsupported platform: $(UNAME_S))
endif

# ========================
# Build mode default
# ========================
MODE ?= release

# OS-specific object directory with build mode
OBJ_DIR := $(OBJ_BASE_DIR)/$(PLATFORM)/$(MODE)

# ========================
# OS-specific shell commands
# ========================
ifeq ($(PLATFORM),Windows)
    SHELL := cmd.exe
    TARGET := $(BIN_DIR)/$(TARGET_BASE).exe
    TARGET_NATIVE := $(BIN_DIR)\$(TARGET_BASE).exe
    MKDIR_CMD  = if not exist "$(OBJ_DIR)" mkdir "$(OBJ_DIR)"
    BINDIR_CMD = if not exist "$(BIN_DIR)" mkdir "$(BIN_DIR)"
    WEBDIR_CMD = if not exist "$(BIN_DIR)\web" mkdir "$(BIN_DIR)\web"
    RMEXE_CMD  = if exist "$(TARGET_NATIVE)" del /q "$(TARGET_NATIVE)"
    RUN_CMD    = "$(CURDIR)/$(TARGET)"
    BLANK_CMD  = echo.
    PLATFORM_LIBS := -lopengl32 -lgdi32 -lwinmm
else
    TARGET := $(BIN_DIR)/$(TARGET_BASE)
    MKDIR_CMD  = mkdir -p "$(OBJ_DIR)"
    BINDIR_CMD = mkdir -p "$(BIN_DIR)"
    WEBDIR_CMD = mkdir -p "$(BIN_DIR)/web"
    RMEXE_CMD  = rm -f "$(TARGET)"
    RUN_CMD    = "$(CURDIR)/$(TARGET)"
    BLANK_CMD  = echo
    ifeq ($(PLATFORM),macOS)
        PLATFORM_LIBS := -framework Cocoa -framework IOKit -framework CoreVideo -framework CoreAudio -framework CoreFoundation -framework OpenGL
    else
        PLATFORM_LIBS := -lGL -lm -lpthread -ldl -lrt -lX11
    endif
endif

# ========================
# Include + lib paths
# ========================
INCLUDES := -I"$(CURDIR)/include"
COMMON_LDFLAGS := -L"$(CURDIR)/lib/$(PLATFORM)" -L"$(CURDIR)/lib" -lraylib $(CUSTOM_LIBS)
LDFLAGS := $(COMMON_LDFLAGS) $(PLATFORM_LIBS)

# ========================
# Build mode selection
# ========================
ifeq ($(MODE),debug)
    CFLAGS   := $(STD_FLAGS) $(WARNING_FLAGS) $(CUSTOM_FLAGS) -Og -g -D_DEBUG
    CXXFLAGS := $(CXX_STD_FLAGS) $(WARNING_FLAGS) $(CUSTOM_FLAGS) -Og -g -D_DEBUG
endif
ifeq ($(MODE),release)
    CFLAGS   := $(STD_FLAGS) $(WARNING_FLAGS) $(CUSTOM_FLAGS) -O2 -DNDEBUG
    CXXFLAGS := $(CXX_STD_FLAGS) $(WARNING_FLAGS) $(CUSTOM_FLAGS) -O2 -DNDEBUG
endif

# ========================
# Source discovery
# ========================
C_SOURCES   := $(wildcard $(SRC_DIR)/*.c)
CPP_SOURCES := $(wildcard $(SRC_DIR)/*.cpp)
C_OBJECTS   := $(patsubst $(SRC_DIR)/%.c,$(OBJ_DIR)/%.o,$(C_SOURCES))
CPP_OBJECTS := $(patsubst $(SRC_DIR)/%.cpp,$(OBJ_DIR)/%.o,$(CPP_SOURCES))
OBJECTS := $(C_OBJECTS) $(CPP_OBJECTS)

# Use C++ linker if any C++ files exist
ifeq ($(strip $(CPP_SOURCES)),)
    LINKER := $(CC)
else
    LINKER := $(CXX)
endif

.PHONY: all build debug release run clean clean-output help info debug-run purge

# ========================
# Web (Emscripten) build
# Requires the emsdk (emcc) to be installed and activated in your shell.
# ========================
WEB_DIR    := $(BIN_DIR)/web
WEB_TARGET := $(WEB_DIR)/index.html
WEB_SHELL  := web/shell.html
WEB_LIB    := lib/Web/libraylib.web.a
# Heap size in bytes (default 128 MB)
WEB_HEAP   ?= 134217728
# true = keep the normal while(!WindowShouldClose()) loop (ASYNCIFY)
WEB_ASYNCIFY ?= true

ifeq ($(strip $(CPP_SOURCES)),)
    WEB_CC := emcc
    WEB_STD := -std=$(C_STD)
else
    WEB_CC := em++
    WEB_STD := -std=$(CXX_STD)
endif

ifeq ($(MODE),debug)
    WEB_OPT := -O0 -g -D_DEBUG -sASSERTIONS=1
else
    WEB_OPT := -O3 -DNDEBUG
endif

WEB_FLAGS := $(WEB_STD) $(WARNING_FLAGS) $(CUSTOM_FLAGS) $(WEB_OPT) -DPLATFORM_WEB
WEB_LDFLAGS := -sUSE_GLFW=3 -sTOTAL_MEMORY=$(WEB_HEAP) -sFORCE_FILESYSTEM=1 \
               -sEXPORTED_RUNTIME_METHODS=ccall -sMINIFY_HTML=0 --shell-file $(WEB_SHELL)
ifeq ($(WEB_ASYNCIFY),true)
    WEB_LDFLAGS += -sASYNCIFY
endif
# Everything in assets/ is packed into the .data file and appears as "assets/..." at runtime
ifneq ($(wildcard assets),)
    WEB_LDFLAGS += --preload-file assets@assets
endif

.PHONY: web web-run

# ========================
# Targets
# ========================
all: build

build: build-info $(TARGET)

web:
	@$(WEBDIR_CMD)
	@echo Building for Web - mode: $(MODE)
	$(WEB_CC) -o "$(WEB_TARGET)" $(C_SOURCES) $(CPP_SOURCES) $(WEB_FLAGS) $(INCLUDES) "$(WEB_LIB)" $(CUSTOM_LIBS) $(WEB_LDFLAGS)
	@echo Done: $(WEB_TARGET)

web-run: web
	emrun "$(WEB_TARGET)"

debug:
	@$(MAKE) MODE=debug build

release:
	@$(MAKE) MODE=release build

run: build
	@$(BLANK_CMD)
	@echo Running $(TARGET)...
	@$(RUN_CMD)

debug-run: debug
	@$(BLANK_CMD)
	@echo Running debug $(TARGET)...
	@$(RUN_CMD)

info:
	@$(BLANK_CMD)
	@echo ============================
	@echo Platform: $(PLATFORM)
	@echo C Standard: $(C_STD)
	@echo C++ Standard: $(CXX_STD)
	@echo Warning Flags: $(WARNING_FLAGS)
	@echo ============================

build-info:
	@$(BLANK_CMD)
	@echo ============================
	@echo Build Mode: $(MODE)
	@echo Platform: $(PLATFORM)
	@echo C Standard: $(C_STD)
	@echo C++ Standard: $(CXX_STD)
	@echo Warning Flags: $(WARNING_FLAGS)
	@echo Object Dir: $(OBJ_DIR)
	@echo ============================

$(TARGET): $(OBJECTS) | $(BIN_DIR)
	@$(BLANK_CMD)
	@echo Linking...
	$(LINKER) $(OBJECTS) $(LDFLAGS) -o "$(TARGET)"

# ========================
# Compile rules
# ========================
$(OBJ_DIR)/%.o: $(SRC_DIR)/%.c | $(OBJ_DIR)
	@echo Compiling C $< ...
	$(CC) $(CFLAGS) $(INCLUDES) -c "$<" -o "$@"

$(OBJ_DIR)/%.o: $(SRC_DIR)/%.cpp | $(OBJ_DIR)
	@echo Compiling C++ $< ...
	$(CXX) $(CXXFLAGS) $(INCLUDES) -c "$<" -o "$@"

$(OBJ_DIR):
	@$(MKDIR_CMD)

$(BIN_DIR):
	@$(BINDIR_CMD)

# ========================
# Cleanup
# ========================
clean:
	@echo "Cleaning build artifacts for $(PLATFORM)..."
ifeq ($(PLATFORM),Windows)
	@if exist "$(OBJ_BASE_DIR)\$(PLATFORM)" rmdir /s /q "$(OBJ_BASE_DIR)\$(PLATFORM)" 2>nul
	@ if exist "$(OBJ_BASE_DIR)" ( \
        dir /b /a-d "$(OBJ_BASE_DIR)" 2>nul | findstr . >nul || \
        rmdir /q "$(OBJ_BASE_DIR)" 2>nul \
      )
	@ if exist "$(TARGET_NATIVE)" del /q /f "$(TARGET_NATIVE)" 2>nul
	@ if exist "$(BIN_DIR)\web" rmdir /s /q "$(BIN_DIR)\web" 2>nul
	@ if exist "$(BIN_DIR)" rmdir "$(BIN_DIR)" 2>nul
else
	@ rm -rf "$(OBJ_BASE_DIR)/$(PLATFORM)" 2>/dev/null
	@ rmdir "$(OBJ_BASE_DIR)" 2>/dev/null || true
	@ rm -f "$(TARGET)" 2>/dev/null
	@ rm -rf "$(BIN_DIR)/web" 2>/dev/null
	@ rmdir "$(BIN_DIR)" 2>/dev/null || true
endif
	@echo "Done."

clean-output:
	@echo Removing output file for $(PLATFORM)...
	@$(RMEXE_CMD)
	@echo Done.

purge:
	@echo "NUKING all build artifacts (all OS outputs)..."
ifeq ($(PLATFORM),Windows)
	@if exist "$(OBJ_BASE_DIR)" rmdir /s /q "$(OBJ_BASE_DIR)"
	@if exist "$(BIN_DIR)" rmdir /s /q "$(BIN_DIR)"
else
	@rm -rf "$(OBJ_BASE_DIR)"
	@rm -rf "$(BIN_DIR)"
endif
	@echo All build outputs removed.

help:
	@$(BLANK_CMD)
	@echo Available targets:
	@echo   make / make release  - Build in release mode (-O2 -DNDEBUG)
	@echo   make debug           - Build in debug mode (-Og -g -D_DEBUG)
	@echo   make run             - Build and run (release mode)
	@echo   make web             - Build for the browser with Emscripten (bin/web/index.html)
	@echo   make web-run         - Build for web and open it with emrun
	@echo   make debug-run       - Build and run (debug mode)
	@echo   make clean           - Remove current OS/mode objects + exe
	@echo   make clean-output    - Remove only OS executable
	@echo   make purge           - Remove all objects and all executables
	@echo   make info            - Show build configuration
	@$(BLANK_CMD)
	@echo Configurable flags (set to true/false):
	@echo   WALL=$(WALL)         - Enable -Wall warnings
	@echo   WERROR=$(WERROR)     - Treat warnings as errors
	@echo   WEXTRA=$(WEXTRA)     - Enable -Wextra warnings
	@echo   WPEDANTIC=$(WPEDANTIC) - Enable -Wpedantic
	@echo   WSHADOW=$(WSHADOW)   - Enable -Wshadow
	@$(BLANK_CMD)
	@echo Example: make WERROR=false WEXTRA=true
	@$(BLANK_CMD)
