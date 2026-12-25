.PHONY: help test check build upgrade link lint clean

PREFIX ?= $(HOME)/.local

help:    ## Show this help
	@grep -E '^[a-z]+:.*##' $(MAKEFILE_LIST) | sed 's/:.*##/\t/'

check:   ## Report whether a new version exists
	@src/bin/claude-desktop-upgrade --check

build:   ## Build the newest RPM into dist/
	src/build.sh

upgrade: ## Build and install the newest version (sudo)
	src/bin/claude-desktop-upgrade

link:    ## Put claude-desktop-upgrade on PATH
	mkdir -p $(PREFIX)/bin
	ln -sfn $(CURDIR)/src/bin/claude-desktop-upgrade $(PREFIX)/bin/claude-desktop-upgrade

lint:    ## Check shell syntax
	for f in src/build.sh src/bin/* src/lib/*.sh tests/*.sh; do bash -n $$f || exit 1; done
	if command -v shellcheck >/dev/null; then shellcheck -x src/build.sh src/bin/* src/lib/*.sh tests/*.sh; fi

clean:   ## Delete built packages
	rm -f dist/*.rpm

test:    ## Run the tests (no network)
	tests/test_common.sh
