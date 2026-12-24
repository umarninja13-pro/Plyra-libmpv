#!/bin/bash -e

. ../../include/path.sh

build=_build$ndk_suffix

if [ "$1" == "build" ]; then
	true
elif [ "$1" == "clean" ]; then
	rm -rf $build
	exit 0
else
	exit 255
fi

unset CC CXX # meson wants these unset

# FreeType looks for HarfBuzz at configure time and falls back to dynamically
# loading libharfbuzz.so.0 (unavailable on Android) when it is missing. Do a
# bootstrap HarfBuzz pass first so a cold prefix still links it statically;
# buildall's normal HarfBuzz build later adds FreeType (hb-ft) support back.
if [ ! -f "$prefix_dir/lib/pkgconfig/harfbuzz.pc" ]; then
	( cd ../harfbuzz && ../../scripts/harfbuzz.sh bootstrap )
fi

meson setup $build --cross-file "$prefix_dir"/crossfile.txt

ninja -C $build -j$cores
DESTDIR="$prefix_dir" ninja -C $build install
