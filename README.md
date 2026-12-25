# Plyra-libmpv

Plyra-libmpv is an Android library (AAR) that packages **libmpv**, **FFmpeg**
and the mpv-android Kotlin/JNI player layer for use inside other Android apps.
It is based on [mpvRex-libmpv](https://github.com/mpvRex/mpvRex-libmpv), a fork
of [mpv-android](https://github.com/mpv-android/mpv-android).

The library is not an app and has no player UI of its own. It exposes the
`is.xyz.mpv` API for embedding libmpv playback in a host application, plus
helpers for fast thumbnails, clip export, audio-envelope scanning and subtitle
font / TLS CA asset handling.

## Used by

- **[Plyra Player](https://github.com/umarninja13-pro/Plyra-Player)** — the Android media player this library was built for; a real-world example of Plyra-libmpv in production.

## Contents

The library artifact is `com.umkt:plyra-libmpv:0.1.0` (AAR, POM and sources
JAR). Each AAR contains:

- `classes.jar` — Kotlin API in package `is.xyz.mpv` (`MPVLib`, `MPVNode`,
  `BaseMPVView`, `FastThumbnails`, `FastClipper`, `Utils`, `KeyMapping`).
- `jni/<abi>/` — native libraries for `armeabi-v7a`, `arm64-v8a`, `x86` and
  `x86_64`: `libmpv.so`, `libplayer.so`, FFmpeg shared libraries (`libavcodec`,
  `libavdevice`, `libavfilter`, `libavformat`, `libavutil`, `libswresample`,
  `libswscale`) and `libc++_shared.so`.
- `assets/subfont.ttf` — Go Noto Current-Regular 2.012 (SIL OFL 1.1).
- `assets/cacert.pem` — Mozilla CA root bundle converted for TLS validation
  (MPL 2.0).

Other artifact properties:

- Package / namespace: `is.xyz.mpv`
- Minimum SDK: 24 (`APP_PLATFORM` for native code is `android-23`; the AAR
  manifest declares `minSdkVersion 24`)
- Compile SDK: 35
- Library manifest declares `android.permission.INTERNET` (for network
  playback), which is merged into the host app manifest.
- Native dependency versions and commits are pinned in
  [`buildscripts/include/depinfo.sh`](buildscripts/include/depinfo.sh).

## Using it

Plyra-libmpv is published to a public Maven repository at
`https://umarninja13-pro.github.io/Plyra-libmpv`. Point Gradle at that
repository:

```kotlin
// settings.gradle.kts (or repositories in your project)
dependencyResolutionManagement {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://umarninja13-pro.github.io/Plyra-libmpv") }
    }
}

// app/build.gradle.kts
dependencies {
    implementation("com.umkt:plyra-libmpv:0.1.0")
}
```

Alternatively, copy the AAR and declare it directly:

```kotlin
dependencies {
    implementation(files("libs/plyra-libmpv-0.1.0.aar"))
    // Also declare the POM runtime dependencies when using the AAR file directly:
    implementation("org.jetbrains.kotlin:kotlin-stdlib:2.2.21")
    implementation("androidx.core:core-ktx:1.13.1")
}
```

### Minimal playback example

`MPVLib` is a process-wide singleton backed by native globals in `libplayer`;
create/initialize it once and destroy it when finished. `BaseMPVView` is an
abstract `SurfaceView` that handles surface attach/detach and playback
lifecycle; subclass it if you want an mpv-backed view. (`MPVView` itself is
`internal` to the library.)

```kotlin
import `is`.xyz.mpv.FastClipper
import `is`.xyz.mpv.FastThumbnails
import `is`.xyz.mpv.MPVLib
import `is`.xyz.mpv.Utils

fun setUpPlayer(context: Context) {
    // Copies assets/subfont.ttf and assets/cacert.pem into context.filesDir
    Utils.copyAssets(context)

    // Optional: enable FastThumbnails / fast clipping support
    FastThumbnails.initialize(context)

    MPVLib.create(context)
    MPVLib.setOptionString("config", "yes")
    MPVLib.setOptionString("config-dir", context.filesDir.path)
    MPVLib.setOptionString("gpu-shader-cache-dir", context.cacheDir.path)
    MPVLib.setOptionString("tls-ca-file", "${context.filesDir.path}/cacert.pem")
    MPVLib.init()
}

// When a Surface is ready:
MPVLib.attachSurface(surface)
MPVLib.command("loadfile", "/path/to/video.mp4")

// Before releasing resources:
MPVLib.detachSurface()
MPVLib.destroy()
```

Helper examples:

```kotlin
val thumbnail = FastThumbnails.generate(
    path = "/path/to/video.mp4",
    position = 2.0,       // seconds
    dimension = 512,
    useHwDec = true,
)

val clipResult = FastClipper.cutClip(
    inputPath = "/path/to/input.mp4",
    outputPath = "/path/to/output.mp4",
    startSec = 5.0,
    endSec = 12.0,
)
```

`FastThumbnails.generateAsync(...)` and `FastClipper.cutClipAsync(...)` provide
`suspend` variants that run on `Dispatchers.IO`.

## Building

Native compilation is supported on Linux and macOS only (Windows/WSL does not
work). The `release` GitHub Actions workflow performs the same steps and uploads
the resulting Maven repository as a workflow artifact.

Prerequisites:

- JDK 17 and Android SDK (the scripts can download command-line tools, platform
  35 and build-tools 35.0.0; NDK `r29` / `29.0.14206865` is selected or
  downloaded automatically)
- `autoconf`, `pkg-config`/`pkgconf`, `libtool`, `ninja-build`, `gperf`, `nasm`,
  `unzip`, `wget`, `xz-utils`, `python3-pip`
- Meson **1.12.1** (`pip3 install "meson==1.12.1"`; 1.13.x emits an invalid
  rpath in cross builds)
- `git`

Steps:

```sh
cd buildscripts

# Fetch SDK/NDK and all pinned dependency sources
./download.sh

# Build dependencies + libmpv for all four ABIs
./buildall.sh --arch x86 mpv
./buildall.sh --arch x86_64 mpv
./buildall.sh --arch arm64 mpv
./buildall.sh --arch armv7l mpv

# Build libplayer (and the Gradle project)
./buildall.sh

# Fill version placeholders from the compiled libraries
./scripts/write_versions.sh arm64

# Create the local Maven repository:
# app/build/repo/com/umkt/plyra-libmpv/<version>/
cd ..
./gradlew publishReleasePublicationToMavenRepository
```

The version defaults to `0.1.0`; set `VERSION_TAG` in the environment to
override it for a publish, as the `release` workflow does. See
[`buildscripts/README.md`](buildscripts/README.md) for native build details and
single-component rebuilds.

## Licensing

The project's own source code is distributed under the MIT License in the
repository root [`LICENSE`](LICENSE) (preserved from mpv-android). The AAR also
bundles third-party binaries and assets under several licenses, including
GPL-3.0-or-later, LGPL-2.1-or-later, Apache-2.0, MIT, BSD, ISC, zlib, OFL-1.1
and MPL-2.0. See [`NOTICE`](NOTICE) and [`licenses/`](licenses/) for the
component-by-component inventory, versions/commits, license texts, and the
GPLv3+ corresponding-source and compliance notes.

**Important:** FFmpeg is built with `--enable-gpl --enable-version3`, so the
bundled FFmpeg libraries are GPL-3.0-or-later, and `libmpv.so` links against
them. Distributing the AAR or an app containing it requires compliance with
the GPLv3+ (including Corresponding Source availability) for those binaries.
Read [`NOTICE`](NOTICE) before distributing.

## Credits

- [mpv](https://github.com/mpv-player/mpv) — the media playback engine behind
  libmpv.
- [mpv-android](https://github.com/mpv-android/mpv-android) — the Android
  libmpv JNI/Kotlin layer and build scripts this project derives from.
- [mpvRex-libmpv](https://github.com/mpvRex/mpvRex-libmpv) — the library fork
  that added modularization, fast thumbnails, Vulkan support and related
  native helpers.
- [FFmpeg](https://ffmpeg.org/) — decoding, demuxing, filtering, remuxing and
  thumbnail/clip support.

Additional bundled components (libass, libplacebo, dav1d, mbedTLS, libxml2,
FreeType, FriBidi, HarfBuzz, libunibreak, Lua, shaderc/glslang/SPIRV, Android
NDK libc++) and their licenses are listed in [`NOTICE`](NOTICE).
