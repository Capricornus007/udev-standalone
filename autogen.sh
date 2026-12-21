#!/bin/sh
set -xe
autoreconf -f -i -s

# The man pages need xsltproc. Building the rest of the tree does not,
# so a missing xsltproc must not abort this script.
if command -v xsltproc >/dev/null 2>&1; then
	cd man
	./make.sh
else
	echo "xsltproc not found; skipping man page generation" >&2
fi
