BINARY = awake
PREFIX ?= $(HOME)/.local/bin

.PHONY: build install uninstall clean

build:
	swiftc -O Sources/main.swift -o $(BINARY)

install: build
	install -d $(PREFIX)
	install $(BINARY) $(PREFIX)/$(BINARY)

uninstall:
	rm -f $(PREFIX)/$(BINARY)

clean:
	rm -f $(BINARY)
