# udev-standalone

A standalone userspace device manager: the udev daemon, `udevadm`, the rules
engine, the hardware database and `libudev`, with **no systemd runtime
dependency**.

This tree is a rewrite assembled from several downstream projects instead of a
fork of the systemd source tree:

- **eudev** v3.3.0 (main branch: udevd, udevadm, rules, libudev, builtins;
  `UDEV_VERSION=262`)
- **libudev-zero** (design reference for a daemonless libudev)
- **mdevd** (design reference for a non-forking netlink event model)
- **udev-rules** (rules parser/linter reference)

The runtime paths use `/etc/udev` and `/run/udev`, and the hwdb tool is
installed as `udev-hwdb`. See `MERGE-SOURCES.md` for the merge notes
(written in Chinese).

## Status

- Builds with GCC and autotools.
- `libudev.so.1` exports the same symbol set as systemd 262's libudev.
- The test suite in `test/` covers rules syntax, hwdb, dmi memory id,
  collect, event-device, json-writer, scsi_id, udev-devlink and the Perl-based
  `udev-test.pl`. `udev-test.pl` needs root and the ability to create device
  nodes.

## Build

Dependencies: a C compiler, make, autoconf, automake, libtool, pkg-config,
gperf, and optionally libkmod, libblkid and libxslt (man pages).

```sh
./autogen.sh
./configure --prefix=/usr --sysconfdir=/etc --libdir=/usr/lib \
            --disable-selinux --disable-manpages
make
make check
make install
```

Useful configure options:

- `--disable-selinux` - build without SELinux support.
- `--disable-manpages` - skip the man pages (needs libxslt).
- `--disable-blkid` - do not link against libblkid.
- `--disable-kmod` - do not use libkmod for module loading.

For a 32-bit `libudev` on a multilib system, configure a second tree:

```sh
CC="gcc -m32" ./configure --prefix=/usr --libdir=/usr/lib32 \
                --host=i686-pc-linux-gnu --disable-selinux --disable-manpages
make -C src/libudev
make -C src/libudev DESTDIR=$PWD/DESTDIR install
cp -Rv DESTDIR/usr/lib32/* /usr/lib32
```

## OpenRC

This tree does not ship init scripts; OpenRC provides them. After installation:

```sh
udev-hwdb update
rc-update add udev sysinit
rc-update add udev-trigger sysinit
rc-update add udev-settle sysinit
```

OpenRC's `udev`, `udev-trigger` and `udev-settle` services start the daemon,
replay the coldplug events and wait for the queue to settle.

## License

GPL-2.0-or-later. Parts are derived from eudev and, historically, from
systemd; the original copyright notices are retained as required by the
license.
