APP := Screminder.app
MAC := $(APP)/Contents/MacOS
RES := $(APP)/Contents/Resources
SWIFT := xcrun swiftc -swift-version 5 -target $(shell uname -m)-apple-macos14.0
SOURCES := $(wildcard Sources/*.swift)

.PHONY: all run test clean
all: $(MAC)/Screminder

$(MAC)/Screminder: $(SOURCES) Info.plist Resources/Localizations.json .build/AppIcon.icns Makefile
	mkdir -p $(RES) $(MAC)
	cp Info.plist $(APP)/Contents/
	cp .build/AppIcon.icns $(RES)/
	cp Resources/Localizations.json $(RES)/
	$(SWIFT) -O $(SOURCES) -o $@
	codesign --force --sign - $(APP)

.build/AppIcon.icns: Tools/Icon.swift
	mkdir -p .build/AppIcon.iconset
	xcrun swift Tools/Icon.swift
	iconutil -c icns .build/AppIcon.iconset -o $@

run: all
	open $(APP)

test: all
	python3 Tools/ValidateLocalizations.py
	$(SWIFT) -D TESTING $(SOURCES) Tools/Checks.swift -o .build/checks
	.build/checks

clean:
	rm -rf .build $(APP)
