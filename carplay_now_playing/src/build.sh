#!/bin/sh
# Rebuilds the two libraries (ARM, glibc 2.18 like the NAC). Needs zig 0.14 or later.
#   ZIG=/path/to/zig sh src/build.sh
#
# The start function is named _init, not marked as a constructor: a constructor needs a
# .rel.dyn section, the linker puts .ARM.exidx between it and .rel.plt, and the NAC's loader
# (glibc 2.18), which takes the two for one block under "-z now", then crashes every program
# started with the library. Without .rel.dyn there is nothing to confuse. Checked below.
set -eu
cd "$(dirname "$0")"
ZIG=${ZIG:-zig}
OUT=${OUT:-../bin}
mkdir -p "$OUT"
for lib in patch cover; do
    "$ZIG" cc -target arm-linux-gnueabihf.2.18 -mcpu=cortex_a9 -std=gnu11 -Os -g0 -s \
        -Wall -Wextra -Werror -fPIC -fvisibility=hidden -fno-builtin -fno-sanitize=all \
        -fno-unwind-tables -fno-asynchronous-unwind-tables -fno-stack-protector \
        -shared -Wl,-soname,libcarplay_now_playing_$lib.so -Wl,-z,relro -Wl,-z,now \
        -Wl,--build-id=none -o "$OUT/libcarplay_now_playing_$lib.so" "$lib.c"
    if grep -q -a -F .rel.dyn "$OUT/libcarplay_now_playing_$lib.so"; then
        echo "$lib: has a .rel.dyn section, would crash on the NAC" >&2
        rm -f "$OUT/libcarplay_now_playing_$lib.so"
        exit 1
    fi
done
rm -f "$OUT"/*.lib "$OUT"/*.pdb
ls -l "$OUT"
(cd "$OUT" && { sha256sum ./*.so 2>/dev/null || shasum -a 256 ./*.so; } > SHA256SUMS)
