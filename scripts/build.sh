#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ "$(uname -s)" != Darwin ]]; then
    echo "需要 macOS、Xcode iPhoneOS SDK 和 ldid。" >&2
    exit 1
fi
command -v ldid >/dev/null || { echo "请先安装 ldid" >&2; exit 1; }
mkdir -p build dist
export TMPDIR="$PWD/build"
export CLANG_MODULE_CACHE_PATH="$PWD/build/ModuleCache"
bash scripts/check.sh
sdk="$(xcrun --sdk iphoneos --show-sdk-path)"
common=(-isysroot "$sdk" -miphoneos-version-min=16.0 -arch arm64 -Os -fobjc-arc -fblocks
        -fvisibility=hidden -Wall -Wextra -Wno-unused-parameter -Wno-deprecated-declarations
        -framework Foundation -framework UIKit -framework CoreGraphics)
xcrun --sdk iphoneos clang "${common[@]}" -arch arm64e -dynamiclib \
    -install_name /var/jb/Library/MobileSubstrate/DynamicLibraries/Respring.dylib \
    Tweak/Tweak.m -o build/Respring.dylib
xcrun --sdk iphoneos clang "${common[@]}" -arch arm64e -dynamiclib \
    -install_name /var/jb/Library/ControlCenter/Bundles/RespringCC.bundle/RespringCC \
    -Wl,-undefined,dynamic_lookup \
    CC/RespringCC.m -o build/RespringCC
ldid -S build/Respring.dylib
ldid -S build/RespringCC
xcrun lipo build/Respring.dylib -verify_arch arm64 arm64e
xcrun lipo build/RespringCC -verify_arch arm64 arm64e
python3 -B scripts/package.py --tweak build/Respring.dylib --cc build/RespringCC --output dist
