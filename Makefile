export PATH := $(HOME)/.swiftly/bin:$(PATH)
SWIFT := $(HOME)/.swiftly/bin/swift
export TOOLCHAIN_DIR ?= $(shell $(HOME)/.swiftly/bin/swiftly use --print-location 2>/dev/null)
export SDKROOT ?= $(shell PATH=$(HOME)/.swiftly/bin:$$PATH scripts/pick-sdk.sh)

SWIFTLINT_VERSION := 0.65.1
SWIFTLINT_SHA256 := c1e429b0599cf1b516f369a2d9ec04eaf0e436f3c12b637df8851fa52ff694d0
TOOLS := .tools
SWIFTLINT := $(TOOLS)/swiftlint
SWIFT_FLAGS := --disable-sandbox -Xswiftc -warnings-as-errors
APP := build/Afterlid.app

.PHONY: check format lint test test-scripts coverage arch slop build app install report clean

check: lint arch slop test coverage test-scripts

$(SWIFTLINT):
	mkdir -p $(TOOLS)
	curl -fsSL -o $(TOOLS)/swiftlint.zip \
	  https://github.com/realm/SwiftLint/releases/download/$(SWIFTLINT_VERSION)/portable_swiftlint.zip
	echo "$(SWIFTLINT_SHA256)  $(TOOLS)/swiftlint.zip" | shasum -a 256 -c -
	unzip -oq $(TOOLS)/swiftlint.zip swiftlint -d $(TOOLS)
	rm $(TOOLS)/swiftlint.zip

format:
	$(SWIFT) format format --in-place --recursive Sources Tests Package.swift

lint: $(SWIFTLINT)
	$(SWIFT) format lint --strict --recursive Sources Tests Package.swift
	$(SWIFTLINT) lint --quiet

arch:
	scripts/check-architecture.sh

slop:
	scripts/check-slop.sh

test:
	$(SWIFT) test $(SWIFT_FLAGS) --enable-code-coverage

coverage: test
	scripts/check-coverage.sh

build:
	$(SWIFT) build $(SWIFT_FLAGS) -c release

app: build
	scripts/bundle-app.sh

install: check app
	rm -rf ~/Applications/Afterlid.app
	mkdir -p ~/Applications
	cp -R $(APP) ~/Applications/


report:
	scripts/sleep-report.py

clean:
	rm -rf .build build

test-scripts:
	python3 -m unittest discover -s scripts -p 'test_*.py'
