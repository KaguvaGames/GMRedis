#!/bin/bash
# Builds libGMRedis.so for Android with the NDK's clang directly (no CMake needed), with the same sources and flags
# as the generated CMake (cmake/android/extgen_post_project.cmake): c++_static, hidden runtime symbols, stripped
# debug info, 16 KB page alignment. Output: extensions/GMRedis/AndroidSource/libs/<ABI>/libGMRedis.so
#     bash build_android.sh [ndk folder]     (default: $ANDROID_NDK_HOME, else C:/Android/sdk/ndk/<newest>)
set -eu
REPO=$(cd "$(dirname "$0")/../.." && pwd)
SRC="$REPO/source/Redis_gml/extensions/GMRedis/source"
NDK="${1:-${ANDROID_NDK_HOME:-$(ls -d /c/Android/sdk/ndk/[0-9]* 2>/dev/null | sort -V | tail -1)}}"
BINDIR=$(ls -d "$NDK"/toolchains/llvm/prebuilt/*/bin | head -1)
CC="$BINDIR/clang"; CXX="$BINDIR/clang++"
[ -x "$CC" ] || [ -x "$CC.exe" ] || { echo "NDK clang not found under $NDK"; exit 1; }
API=21
OBJ="$REPO/_work_android"; rm -rf "$OBJ"
HI="$SRC/third_party/vendor/hiredis"
for ABI in arm64-v8a armeabi-v7a x86_64; do
  case $ABI in
    arm64-v8a)   T=aarch64-linux-android$API ;;
    armeabi-v7a) T=armv7a-linux-androideabi$API ;;
    x86_64)      T=x86_64-linux-android$API ;;
  esac
  O="$OBJ/$ABI"; mkdir -p "$O"
  for f in alloc async hiredis net read sds sockcompat; do
    "$CC" --target=$T -fPIC -O2 -g0 -std=c99 -w -c "$HI/$f.c" -o "$O/hi_$f.o"
  done
  CXXFLAGS="--target=$T -fPIC -O2 -g0 -std=c++17 -Wall -Wextra -DOS_ANDROID -DEXTGEN_HAS_JNI=1 \
    -I$SRC/code_gen -I$SRC/code_gen/core -I$SRC/code_gen/android -I$SRC/src -I$SRC/src/native -isystem $HI -isystem $HI/.."
  for f in "$SRC"/code_gen/core/*.cpp "$SRC"/code_gen/android/*.cpp "$SRC"/code_gen/native/*.cpp "$SRC"/src/native/*.cpp; do
    "$CXX" $CXXFLAGS -c "$f" -o "$O/$(basename "$f" .cpp).o"
  done
  OUTD="$SRC/../AndroidSource/libs/$ABI"; mkdir -p "$OUTD"
  "$CXX" --target=$T -shared -static-libstdc++ -o "$OUTD/libGMRedis.so" "$O"/*.o -llog -landroid \
    -Wl,--exclude-libs,ALL -Wl,--strip-debug -Wl,-z,max-page-size=16384 -Wl,--no-undefined -Wl,-soname,libGMRedis.so
  echo "$ABI: $(wc -c < "$OUTD/libGMRedis.so") bytes"
done
