VERSION := $(shell plutil -extract CFBundleShortVersionString raw Info.plist)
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

.PHONY: package
package: test
	mkdir -p dist
	xcrun swiftc -swift-version 5 -target x86_64-apple-macos14.0 -O $(SOURCES) -o .build/Screminder-intel
	xcrun swiftc -swift-version 5 -target arm64-apple-macos14.0 -O $(SOURCES) -o .build/Screminder-arm
	xcrun lipo -create .build/Screminder-intel .build/Screminder-arm -output $(MAC)/Screminder
	codesign --force --sign - $(APP)
	codesign --verify --strict --deep $(APP)
	ditto -c -k --keepParent $(APP) dist/Screminder-$(VERSION)-universal.zip
	cd dist && shasum -a 256 Screminder-$(VERSION)-universal.zip > Screminder-$(VERSION)-universal.zip.sha256
