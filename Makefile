PROG := tdfiglet
VERSION := $(shell cat VERSION)
SRC := tdfiglet.c
PREFIX ?= /usr/local
# unused-fonts/ are the block and outline fonts the colour-only parser used
# to reject.  They render now, so they install alongside the rest.
FONTS := fonts/* unused-fonts/*
FONTDIR := $(PREFIX)/share/$(PROG)/fonts
CC ?= cc
PYTHON ?= python3
CFLAGS += -DFONT_DIR=\"$(FONTDIR)\" -std=c99 -Wall
DFLAGS = -g
UNAME := $(shell sh -c 'uname -s 2>/dev/null')

ifeq ($(UNAME), Darwin)
	CC = clang
	CFLAGS += -Wunused-result -Wunused-value
	DLAGS += -fsanitize=address -fsanitize=undefined -fsanitize=leak
	LDFLAGS += -liconv
endif

default: $(SRC)
	$(CC) $(CFLAGS) $(LDFLAGS) $(SRC) -o $(PROG)

.PHONY: debug clean install install-tdfx test test-classic test-tdfuture package

install:
	test -d $(PREFIX)/bin || mkdir -p $(PREFIX)/bin
	cp $(PROG) $(PREFIX)/bin
	test -d $(FONTDIR) || mkdir -p $(FONTDIR)
	rm -f $(FONTDIR)/*.tdf
	for i in $(FONTS) ; do cp -v $$i $(FONTDIR) ; done
	chmod ugo+r $(FONTDIR)/*.tdf

debug: $(SRC)
	$(CC) -DDEBUG $(CFLAGS) $(DFLAGS) $(LDFLAGS) $(SRC) -o $(PROG)

clean:
	rm -rf $(PROG) $(PROG).dSYM

test: test-classic test-tdfuture

test-tdfuture: default
	PYTHONDONTWRITEBYTECODE=1 $(PYTHON) -m unittest discover -s tests -v

# Render sample strings with bundled fonts and compare with tests/golden/.
test-classic: default
	sh tests/golden.sh ./$(PROG)

# A binary package for this machine: bin/, share/tdfiglet/fonts/ and the
# copyright notice from the top of tdfiglet.c, in dist/ as
# tdfiglet-<VERSION>-<os>-<arch>.tar.gz.  The font directory compiled into the
# binary is $(PREFIX)/share/tdfiglet/fonts, so unpack into /usr/local.
PKGDIR ?= dist
PKGOS ?= $(shell uname -s | tr A-Z a-z)
PKGARCH ?= $(shell uname -m)
PKGNAME = $(PROG)-$(VERSION)-$(PKGOS)-$(PKGARCH)
package: default
	rm -rf $(PKGDIR)/$(PKGNAME) $(PKGDIR)/$(PKGNAME).tar.gz
	mkdir -p $(PKGDIR)/$(PKGNAME)
	$(MAKE) install PREFIX="$(abspath $(PKGDIR))/$(PKGNAME)" > /dev/null
	sed -n '1,/^ \*\/$$/p' $(SRC) > $(PKGDIR)/$(PKGNAME)/COPYRIGHT-NOTICE
	cp README.md $(PKGDIR)/$(PKGNAME)/
	printf '%s\n' \
		"Copy bin and share into /usr/local:  sudo cp -R bin share /usr/local/" \
		"The binary looks for fonts in /usr/local/share/tdfiglet/fonts." \
		"Without installing:  ./bin/tdfiglet -f share/tdfiglet/fonts/1911.tdf hello" \
		"COPYRIGHT-NOTICE is the notice from the top of tdfiglet.c. Keep it with copies you pass on." \
		> $(PKGDIR)/$(PKGNAME)/INSTALL.txt
	tar -C $(PKGDIR) -czf $(PKGDIR)/$(PKGNAME).tar.gz $(PKGNAME)

install-tdfx:
	install -d "$(DESTDIR)$(PREFIX)/bin" "$(DESTDIR)$(PREFIX)/lib/tdfiglet/tdfuture"
	install -m 755 tdfx "$(DESTDIR)$(PREFIX)/bin/tdfx"
	install -m 644 tdfuture/*.py "$(DESTDIR)$(PREFIX)/lib/tdfiglet/tdfuture/"
