SHELL := /bin/bash
.DEFAULT_GOAL := help
.NOTPARALLEL:

PROJECT := Slopometer.xcodeproj
XCODE_ARGS := -project $(PROJECT) -scheme Slopometer -configuration Debug -destination 'platform=macOS' -derivedDataPath .build/xcode -clonedSourcePackagesDirPath .build/SourcePackages
# Build number = commits on HEAD; commit = short SHA, marked when the tree has edits.
BUILD_NUMBER := $(shell git rev-list --count HEAD 2>/dev/null || echo 1)
BUILD_COMMIT := $(shell git rev-parse --short HEAD 2>/dev/null || echo unknown)$(shell git diff --quiet HEAD 2>/dev/null || echo -modified)
VERSION_ARGS := CURRENT_PROJECT_VERSION=$(BUILD_NUMBER) SLOPOMETER_COMMIT=$(BUILD_COMMIT)
LOCKED_PACKAGES := -disableAutomaticPackageResolution -onlyUsePackageVersionsFromResolvedFile
# Debug build: optimizing swift-syntax takes minutes, linting this repo takes seconds.
FORMATTER_ARGS := --package-path Tools --scratch-path .build/tools-build --disable-automatic-resolution
SWIFT_FORMAT := swift run $(FORMATTER_ARGS) swift-format
FORMATTED := Package.swift Tools/Package.swift App Shared Widget Sources Tests

.PHONY: help doctor setup generate generate-check resolve formatter lint format docs-check test build build-signed validate open run packaging-art dmg

help:
	@printf '%s\n' 'setup       Check tools, regenerate the Xcode project, fetch locked dependencies' 'validate    Run lint, structure/docs checks, core tests, and native app build' 'test        Run the core package tests once' 'build       Build the unsigned Debug app (CI and validation)' 'run         Build a signed Debug app and launch it (manual)' 'open        Open the Xcode project' 'generate-check Fail if the Xcode project differs from project.yml' 'format      Format project-owned Swift files' 'generate    Regenerate the checked-in Xcode project with XcodeGen 2.46.0' 'packaging-art Render the checked-in DMG backgrounds and app icons' 'dmg         Package an app: APP=/path/Slopometer.app DMG=/new/path/Slopometer.dmg'

doctor:
	@bash scripts/doctor.sh

setup:
	@$(MAKE) doctor
	@$(MAKE) generate
	@$(MAKE) resolve

generate:
	@bash scripts/generate.sh

generate-check:
	@bash scripts/check_generated.sh

resolve:
	swift package --force-resolved-versions resolve
	swift package --package-path Tools --scratch-path .build/tools-build --force-resolved-versions resolve
	xcodebuild -resolvePackageDependencies $(XCODE_ARGS) $(LOCKED_PACKAGES)

# CI caches this binary and passes it back as SWIFT_FORMAT.
formatter:
	swift build $(FORMATTER_ARGS) --product swift-format
	@mkdir -p .build/tools
	cp "$$(swift build $(FORMATTER_ARGS) --show-bin-path)/swift-format" .build/tools/swift-format

lint:
	$(SWIFT_FORMAT) lint --parallel --strict --recursive $(FORMATTED)

format:
	$(SWIFT_FORMAT) format --parallel --in-place --recursive $(FORMATTED)

docs-check:
	python3 scripts/check_structure.py

test:
	swift test --disable-automatic-resolution --jobs 4

build:
	xcodebuild $(XCODE_ARGS) $(LOCKED_PACKAGES) $(VERSION_ARGS) -jobs 4 CODE_SIGNING_ALLOWED=NO build

validate:
	@$(MAKE) lint
	@$(MAKE) docs-check
	@$(MAKE) test
	@$(MAKE) build

# Packaging is separate from compilation; APP may point to a stapled Release export.
packaging-art:
	uv run --locked scripts/render_packaging_art.py

dmg:
	@test -n "$(APP)" -a -n "$(DMG)" || (printf '%s\n' 'Usage: make dmg APP=/path/to/Slopometer.app DMG=/new/path/Slopometer.dmg'; exit 1)
	uv run --locked scripts/build_dmg.py "$(APP)" "$(DMG)"

open:
	open $(PROJECT)

build-signed:
	xcodebuild $(XCODE_ARGS) $(LOCKED_PACKAGES) $(VERSION_ARGS) -jobs 4 -allowProvisioningUpdates build

run: build-signed
	@bash scripts/register_build.sh
	open .build/xcode/Build/Products/Debug/Slopometer.app
