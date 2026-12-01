# Kernel Xiaomi raphael (SM8150)

Kernel Linux 4.14 para o **Xiaomi raphael** — Redmi K20 Pro / Mi 9T Pro.

Base: [LineageOS/android_kernel_xiaomi_sm8150](https://github.com/LineageOS/android_kernel_xiaomi_sm8150), branch `lineage-22.2`.
Este repo é específico do raphael: as configs, overlays de DTS e entradas de build
dos outros aparelhos SM8150 da Xiaomi (andromeda, cepheus, crux, nabu, vayu) foram removidas.
Não existe repositório de kernel "common" para clonar: tudo que o kernel precisa está aqui
(BSP SM8150, `techpack/`, DTS base, overlay comum e o defconfig do aparelho).

## Estrutura

| Item | Caminho |
|---|---|
| Defconfig único | `arch/arm64/configs/raphael_defconfig` |
| Overlay de DTS | `arch/arm64/boot/dts/qcom/xiaomi/overlay/raphael/` |
| Entrada do DTBO | `arch/arm64/boot/dts/qcom/raphael-sm8150-overlay.dts` |
| DTS base | `arch/arm64/boot/dts/qcom/sm8150*-xiaomi.dts` |
| Overlay comum (mantido) | `arch/arm64/boot/dts/qcom/xiaomi/overlay/common/` |
| BSP comum (mantido) | `arch/arm64/boot/dts/qcom/xiaomi/base/` |
| Alvo `dtbo.img` | `make dtbo.img` (usa `scripts/dtc/mkdtboimg.py`) |
| Script de build | `./build.sh` |

O símbolo `CONFIG_MACH_XIAOMI_RAPHAEL` liga `MACH_XIAOMI_SM8150`, que liga `MACH_XIAOMI`.
Por isso o bloco do raphael no `arch/arm64/boot/dts/qcom/Makefile` é o único.

## Correções já aplicadas

- `techpack/audio/asoc/sm8150.c`
  - link `Quaternary MI2S TX` não exige mais o codec `tas256x` (inexistente no raphael);
  - links hostless `Quaternary MI2S_RX/TX` não são registrados duas vezes (evita `-EEXIST`).
- `scripts/extract-cert.c`, `scripts/sign-file.c`: compatibilidade com OpenSSL 3 do host.

## Compilar

```bash
TOOLCHAIN_DIR=~/toolchain ./build.sh
```

`TOOLCHAIN_DIR` deve conter `clang/bin` (r450784d) e `gcc/bin` (aarch64-linux-android-4.9).
Se as duas pastas já estiverem no `PATH`, pode rodar só `./build.sh`.

Manualmente é o mesmo que:

```bash
make -j$(nproc) O=out \
  CC=clang HOSTCC=clang HOSTCXX=clang++ \
  CLANG_TRIPLE=aarch64-linux-android- CROSS_COMPILE=aarch64-linux-android- \
  LD=ld.lld AR=llvm-ar LLVM=1 LLVM_IAS=1 \
  raphael_defconfig

make -j$(nproc) O=out \
  CC=clang HOSTCC=clang HOSTCXX=clang++ \
  CLANG_TRIPLE=aarch64-linux-android- CROSS_COMPILE=aarch64-linux-android- \
  LD=ld.lld AR=llvm-ar LLVM=1 LLVM_IAS=1 \
  Image.gz dtbo.img
```

Saídas em `dist/`: `Image.gz`, `dtb` (DTBs base concatenados, vão dentro do boot.img)
e `dtbo.img`.

## Usando dentro da árvore da ROM

Em `device/xiaomi/sm8150-common/BoardConfigCommon.mk`:

```make
TARGET_KERNEL_SOURCE := kernel/xiaomi/raphael
TARGET_KERNEL_CONFIG := raphael_defconfig
```

> O `build/tasks/kernel.mk` da ROM **não** rastreia mudanças nos fontes do kernel.
> Depois de alterar o kernel, apague a imagem antes do `mka bacon`:
>
> ```bash
> rm -f out/target/product/raphael/obj/KERNEL_OBJ/arch/arm64/boot/Image.gz
> ```
