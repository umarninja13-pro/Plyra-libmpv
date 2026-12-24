#!/bin/bash -e

## Dependency versions
# Make sure to keep v_ndk and v_ndk_n in sync, both are listed on the NDK download page

v_sdk=11076708_latest
v_ndk=r29
v_ndk_n=29.0.14206865
v_sdk_platform=35
v_sdk_build_tools=35.0.0

v_lua=5.2.4
v_unibreak=7.0
v_harfbuzz=14.2.1
v_fribidi=1.0.16
v_freetype=2.14.3
v_mbedtls=3.6.5
v_libxml2=2.15.4

# Pinned git sources (exact revisions used for v0.1.2)
v_mpv=ec87451370bfe19ad36976bc27658cce1648828d
v_libplacebo=4cae5a1bdc32084b4757eca9906433d56f3aa3d4
v_libass=e8d515ae1b7021fa2c888daec730b7a90bd6f276
v_dav1d=cb287e947ecb40e1fb6626212143fdb35743c5a7


## Dependency tree

dep_mbedtls=()
dep_dav1d=()
dep_libxml2=()
dep_ffmpeg=(mbedtls dav1d libxml2)
dep_freetype2=()
dep_fribidi=()
dep_harfbuzz=()
dep_unibreak=()
dep_libass=(freetype2 fribidi harfbuzz unibreak)
dep_lua=()
dep_shaderc=()
dep_libplacebo=(shaderc vulkan-headers)
dep_mpv=(ffmpeg libass lua libplacebo)
dep_mpv_android=(mpv)


## for CI workflow

# pinned ffmpeg revision (used for local builds as well as CI)
v_ci_ffmpeg=n8.1.2

# pinned meson version (1.13.x emits an empty -Wl,-rpath, in cross builds)
v_meson=1.12.1

# bump to invalidate cached prefixes after build-script changes
v_build_rev=1

# Vulkan headers used to compile mpv.
#
# The NDK's own headers are far older (r29: VK_HEADER_VERSION 275), while
# mpv >= v0.42.0 uses extensions from up to 1.4.309 without guarding them.
# The version is accepted by meson as-is, which also gives libplacebo (which
# requires VK_VERSION_1_4) a set of headers it agrees to build with.
v_vulkan=1.4.309

# filename used to uniquely identify a build prefix
ci_tarball="prefix-ndk-${v_ndk}-lua-${v_lua}-unibreak-${v_unibreak}-harfbuzz-${v_harfbuzz}-fribidi-${v_fribidi}-freetype-${v_freetype}-mbedtls-${v_mbedtls}-libxml2-${v_libxml2}-ffmpeg-${v_ci_ffmpeg}-vulkan-${v_vulkan}-mpv-${v_mpv}-libplacebo-${v_libplacebo}-libass-${v_libass}-dav1d-${v_dav1d}-meson-${v_meson}-rev-${v_build_rev}.tgz"
