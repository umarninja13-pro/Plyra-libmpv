#!/bin/bash -e

. ../../include/path.sh

if [ "$1" == "build" ]; then
	build=_build$ndk_suffix
	extra_args=()
elif [ "$1" == "bootstrap" ]; then
	# First pass used by freetype2 to break the static FreeType <-> HarfBuzz
	# circular dependency. The normal build below runs again afterwards with
	# FreeType present, enabling HarfBuzz's FreeType (hb-ft) support.
	build=_build_bootstrap$ndk_suffix
	extra_args=(-Dfreetype=disabled)
elif [ "$1" == "clean" ]; then
	rm -rf _build$ndk_suffix _build_bootstrap$ndk_suffix
	exit 0
else
	exit 255
fi

unset CC CXX # meson wants these unset

meson setup "$build" --cross-file "$prefix_dir"/crossfile.txt \
	-Dtests=disabled -Ddocs=disabled \
	-D{raster,vector,gpu,subset}=disabled \
	"${extra_args[@]}"

ninja -C "$build" -j$cores
DESTDIR="$prefix_dir" ninja -C "$build" install
