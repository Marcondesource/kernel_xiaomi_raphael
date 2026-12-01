#!/usr/bin/env bash
# Build standalone do kernel do Xiaomi raphael (Mi 9T Pro / Redmi K20 Pro).
#
# Uso:
#   ./build.sh                -> compila Image.gz + dtbo.img e deixa em dist/
#   ./build.sh clean          -> limpa o out/
#
# Toolchain: coloque clang/gcc no PATH ou aponte TOOLCHAIN_DIR para a pasta
# que contem clang/bin e gcc/bin (ex.: TOOLCHAIN_DIR=~/toolchain).

set -euo pipefail

cd "$(dirname "$0")"

export ARCH=arm64
export SUBARCH=arm64
export CROSS_COMPILE=aarch64-linux-android-
export CLANG_TRIPLE=aarch64-linux-android-

DEFCONFIG=raphael_defconfig
OUT=out
JOBS="${JOBS:-$(nproc)}"
DIST="$PWD/dist"

if [ -n "${TOOLCHAIN_DIR:-}" ]; then
    export PATH="$TOOLCHAIN_DIR/clang/bin:$TOOLCHAIN_DIR/gcc/bin:$PATH"
fi

MAKE_ARGS=(
    CC=clang
    HOSTCC=clang
    HOSTCXX=clang++
    CLANG_TRIPLE="$CLANG_TRIPLE"
    CROSS_COMPILE="$CROSS_COMPILE"
    LD=ld.lld
    AR=llvm-ar
    LLVM=1
    LLVM_IAS=1
)

if [ "${1:-}" = "clean" ]; then
    make O="$OUT" "${MAKE_ARGS[@]}" mrproper
    rm -rf "$DIST"
    exit 0
fi

echo "==> defconfig: $DEFCONFIG"
make -j"$JOBS" O="$OUT" "${MAKE_ARGS[@]}" "$DEFCONFIG"

echo "==> compilando kernel"
make -j"$JOBS" O="$OUT" "${MAKE_ARGS[@]}" Image.gz dtbo.img

mkdir -p "$DIST"
cp "$OUT/arch/arm64/boot/Image.gz" "$DIST/"
cp "$OUT/arch/arm64/boot/dtbo.img" "$DIST/"
find "$OUT/arch/arm64/boot/dts" -name '*.dtb' | sort | xargs cat > "$DIST/dtb"

echo
echo "Saidas em $DIST:"
ls -lh "$DIST"
