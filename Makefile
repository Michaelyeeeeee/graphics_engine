# Windows + MSVC x64 + Vulkan + CMake + Ninja
SHELL := cmd.exe
.SHELLFLAGS := /D /C

CONFIG ?= Debug
BUILD_DIR := build/$(CONFIG)
EXE := $(BUILD_DIR)/GraphicsEngine.exe
PS := powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -Command

# Initialize MSVC in the same PowerShell process that runs CMake.
MSVC = $$ErrorActionPreference = 'Stop'; $$vswhere = Join-Path $${env:ProgramFiles(x86)} 'Microsoft Visual Studio/Installer/vswhere.exe'; if (!(Test-Path $$vswhere)) { throw 'Install Visual Studio C++ Build Tools first.' }; $$vs = & $$vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath; if (!$$vs) { throw 'MSVC C++ Build Tools not found.' }; & (Join-Path $$vs 'Common7/Tools/Launch-VsDevShell.ps1') -Arch amd64 -HostArch amd64 -SkipAutomaticLocation; if (!(Get-Command cl.exe -ErrorAction SilentlyContinue)) { throw 'MSVC initialization failed.' }
CMAKE_CONFIGURE = cmake -S . -B '$(BUILD_DIR)' -G Ninja -DCMAKE_BUILD_TYPE=$(CONFIG); if ($$LASTEXITCODE -ne 0) { exit $$LASTEXITCODE }

.PHONY: all configure build run clean rebuild release run-release help

all: build

configure:
	@$(PS) "$(MSVC); $(CMAKE_CONFIGURE)"

build:
	@$(PS) "$(MSVC); $(CMAKE_CONFIGURE); cmake --build '$(BUILD_DIR)'; exit $$LASTEXITCODE"

run: build
	@$(PS) "& './$(EXE)'; exit $$LASTEXITCODE"

clean:
	@cmake -E rm -rf build

rebuild: clean
	@$(MAKE) build

release:
	@$(MAKE) CONFIG=Release build

run-release:
	@$(MAKE) CONFIG=Release run

help:
	@echo make              Build Debug
	@echo make configure    Configure Debug
	@echo make run          Build and run Debug
	@echo make release      Build Release
	@echo make run-release  Build and run Release
	@echo make clean        Remove all build outputs
	@echo make rebuild      Clean and build Debug