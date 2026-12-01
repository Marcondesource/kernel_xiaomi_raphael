# kernel_xiaomi_raphael

Kernel Linux 4.14 para o Xiaomi **raphael** (Mi 9T Pro / Redmi K20 Pro).
Origem: LineageOS sm8150 (`lineage-22.2`), podado só para o raphael.
Branch `13.0` = Android 13 / LineageOS 20.

## Build

```bash
TOOLCHAIN_DIR=~/toolchain ./build.sh
```

`TOOLCHAIN_DIR` deve conter `clang/bin` (r450784d) e `gcc/bin` (aarch64 4.9);
se já estiverem no `PATH`, basta `./build.sh`.

Saída em `dist/`: `Image.gz`, `dtb` e `dtbo.img`. `./build.sh clean` limpa.

## Estrutura

- `arch/arm64/configs/raphael_defconfig` — defconfig único do aparelho
- `arch/arm64/boot/dts/qcom/raphael-sm8150-overlay.dts` — entrada do DTBO
- `arch/arm64/boot/dts/qcom/xiaomi/overlay/raphael/` — overlay do aparelho
- `scripts/dtc/mkdtboimg.py` — usado pelo alvo `dtbo.img`

## Na árvore da ROM

```make
TARGET_KERNEL_SOURCE := kernel/xiaomi/raphael
TARGET_KERNEL_CONFIG := raphael_defconfig
```

O `kernel.mk` não rastreia os fontes do kernel; antes do `mka bacon`:

```bash
rm -f out/target/product/raphael/obj/KERNEL_OBJ/arch/arm64/boot/Image.gz
```
