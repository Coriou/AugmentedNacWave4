#!/bin/sh
# Builds ../bin/drive_logger for the NAC (ARMv7, glibc 2.18). Tested with zig 0.17.1 (0.13 makes a binary that crashes on the NAC): ZIG=/path/to/zig ./build.sh
set -eu
cd "$(dirname "$0")"
ZIG=${ZIG:-zig}
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
CC="$ZIG cc -target arm-linux-gnueabihf.2.18 -mcpu=cortex_a9 -fno-sanitize=all"
# An empty stand-in to link against; the NAC has the real libdbus-1.so.3
sed -n 's/^[a-zA-Z].*[ *]\(dbus_[a-z_]*\)(.*);$/void \1(void) {}/p' dbus_min.h > "$T/stub.c"
$CC -shared -fPIC -Wl,-soname,libdbus-1.so.3 -o "$T/libdbus-1.so" "$T/stub.c"
mkdir -p ../bin
# -z lazy: without it the NAC's loader can crash on files linked by lld
$CC -std=gnu11 -Os -Wall -Wextra -s -Wl,-z,lazy -o ../bin/drive_logger drive_logger.c -L"$T" -ldbus-1 -lpthread -lrt
ls -l ../bin/drive_logger
