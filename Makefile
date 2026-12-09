
# Makefile for Mulimi Project

# --- Variables ---
# Default target to run when no target is specified
.DEFAULT_GOAL := help
CACHE_PROFILE ?= only-external
CACHE_CONFIGURATION ?= Debug

# --- Main Targets ---

## setup: Sets up the project for the first time. Requires TEAM_ID.
.PHONY: setup
setup:
	@if [ -z "$(TEAM_ID)" ]; then \
		echo "❌ Error: TEAM_ID is not set."; \
		echo "➡️  Usage: make setup TEAM_ID=A1B2C3D4E5"; \
		exit 1; \
	fi
	@echo "🔐 Creating Secrets.xcconfig with your Team ID..."
	@sed "s/YOUR_TEAM_ID/$(TEAM_ID)/g" XCConfig/Secrets.xcconfig.template > XCConfig/Secrets.xcconfig
	@echo "✅ Secrets.xcconfig created successfully."
	@make fetch
	@make generate
	@make hooks
	@echo "\n🚀 Project setup complete! Open Mulimi.xcworkspace to get started."

## fetch: Fetches Tuist dependencies.
.PHONY: install
fetch:
	@echo "📦 Fetching dependencies with Tuist..."
	@mise exec -- tuist install

## generate: Generates the Xcode project.
.PHONY: generate
generate: tuist-setup
	@echo "✨ Generating Xcode project..."
	@mise exec -- tuist generate --configuration "$(CACHE_CONFIGURATION)"

.PHONY: tuist-setup tuist-cache

## tuist-setup: Sets up the Xcode cache service after Tuist authentication.
tuist-setup:
	@case ":$${TUIST_MULIMI_CLOUD_ENABLED:-1}:$${TUIST_MULIMI_CACHE_ENABLED:-1}:" in \
		*:0:*|*:false:*|*:FALSE:*|*:no:*|*:NO:*) echo "Tuist remote cache disabled." ;; \
		*) mise exec -- tuist setup cache ;; \
	esac

## tuist-cache: Warms shared module binaries (CACHE_PROFILE=all-possible includes app modules).
tuist-cache: tuist-setup
	@mise exec -- tuist cache --configuration "$(CACHE_CONFIGURATION)" --cache-profile "$(CACHE_PROFILE)"

## hooks: Configures the repository git hooks path.
.PHONY: hooks
hooks:
	@echo "🪝 Configuring git hooks..."
	@git config core.hooksPath .githooks
	@chmod +x .githooks/pre-commit scripts/lint.sh scripts/lint-fix.sh scripts/check-architecture.sh
	@echo "✅ Git hooks are configured."

## lint: Runs SwiftLint with the shared project config.
.PHONY: lint
lint:
	@./scripts/lint.sh

## lint-fix: Auto-corrects fixable SwiftLint violations and re-runs lint.
.PHONY: lint-fix
lint-fix:
	@./scripts/lint-fix.sh

## arch-check: Runs architecture guardrail checks.
.PHONY: arch-check
arch-check:
	@./scripts/check-architecture.sh

## verify: Runs lint and architecture checks.
.PHONY: verify
verify:
	@make lint
	@make arch-check

.PHONY: preview-build preview-share preview-check

## preview-build: Builds a simulator preview (PREVIEW_PLATFORM=device for a signed iPhone build).
preview-build: PREVIEW_PLATFORM ?= simulator
preview-build:
	@mise exec -- python3 scripts/tuist-preview.py build --platform "$(PREVIEW_PLATFORM)"

## preview-share: Shares a signed iPhone preview (PREVIEW_PLATFORM=simulator for a simulator build).
preview-share: PREVIEW_PLATFORM ?= device
preview-share:
	@mise exec -- python3 scripts/tuist-preview.py share --platform "$(PREVIEW_PLATFORM)"

## preview-check: Tests the preview pipeline without building or uploading.
preview-check:
	@python3 -m unittest discover -s scripts/tests -p 'test_tuist_preview.py'

## clean: Cleans all generated files by Tuist.
.PHONY: clean
clean:
	@echo "🧹 Cleaning up generated files..."
	@tuist clean
	@rm -rf .tuist-version
	@echo "✅ Clean complete."

## help: Shows this help message.
.PHONY: help
help:
	@echo "Usage: make [target]"
	@echo ""
	@echo "Available targets:"
	@awk 'BEGIN {FS = ":.*?## "}; /^##/ {printf "  %-20s %s\n", $$1, $$2}' $(MAKEFILE_LIST)
