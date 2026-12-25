#!/usr/bin/env bash
# Compila o Moonlight para a TV (webOS, ARM 32 bits) e gera o .ipk em tv/build/dist.
# Roda em Linux x86_64 (serve o Ubuntu no WSL). Precisa de: git, curl, cmake, make, gawk, dpkg-deb.
set -euo pipefail

MOONLIGHT_REPO=https://github.com/mariotaku/moonlight-tv
MOONLIGHT_COMMIT=41753dba3d804f1d25707c6583640681be004cba

SDK_URL=https://github.com/openlgtv/buildroot-nc4/releases/download/webos-a38c582/arm-webos-linux-gnueabi_sdk-buildroot-x86_64.tar.gz
SDK_SHA256=04ad3311b48b4557a7002aef56ae2e167478e8e129f37daac04649bddf813616

ARES_URL=https://github.com/webosbrew/ares-cli-rs/releases/download/v0.7.3/ares-package_0.7.3-1_amd64.deb
ARES_SHA256=42dfc3822d15e73285d3dc537042f34c5ac8474dbea5958e83a0aa9aa91ab1b2

# Mesmo arquivo que a receita do moonlight-tv baixa de downloads.xiph.org (ela confere o hash).
OPUS_URL=https://github.com/xiph/opus/releases/download/v1.4/opus-1.4.tar.gz
OPUS_SHA256=c9b32b4253be5ae63d1ff16eea06b94b5f0f2951b7a02aceef58e3a3ce49c51f

# Lista de controles. A receita original baixa a versão do dia e, se falhar, gera uma lista vazia sem avisar.
CONTROLES_REPO=https://github.com/gabomdq/SDL_GameControllerDB
CONTROLES_COMMIT=3fcd764d7663159540146fc2840e044938581c1e

TV_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
BUILD_DIR=${BUILD_DIR:-$TV_DIR/build}
SRC_DIR=$BUILD_DIR/moonlight-tv
SDK_DIR=$BUILD_DIR/arm-webos-linux-gnueabi_sdk-buildroot

baixar() { # url sha256 destino
  if ! echo "$2  $3" | sha256sum -c --status 2>/dev/null; then
    curl -fL --retry 3 -o "$3" "$1"
    echo "$2  $3" | sha256sum -c
  fi
}

mkdir -p "$BUILD_DIR/baixados" "$BUILD_DIR/dist"

baixar "$SDK_URL" "$SDK_SHA256" "$BUILD_DIR/baixados/sdk.tar.gz"
if [ ! -f "$SDK_DIR/.pronto" ]; then
  tar xzf "$BUILD_DIR/baixados/sdk.tar.gz" -C "$BUILD_DIR"
  (cd "$SDK_DIR" && ./relocate-sdk.sh)
  touch "$SDK_DIR/.pronto"
fi

baixar "$ARES_URL" "$ARES_SHA256" "$BUILD_DIR/baixados/ares-package.deb"
dpkg-deb -x "$BUILD_DIR/baixados/ares-package.deb" "$BUILD_DIR/ares"

CONTROLES_DIR=$BUILD_DIR/controles
if [ "$(git -C "$CONTROLES_DIR" rev-parse HEAD 2>/dev/null)" != "$CONTROLES_COMMIT" ] || [ ! -f "$CONTROLES_DIR/gamecontrollerdb.txt" ]; then
  mkdir -p "$CONTROLES_DIR"
  git -C "$CONTROLES_DIR" init -q
  git -C "$CONTROLES_DIR" fetch --depth 1 "$CONTROLES_REPO" "$CONTROLES_COMMIT"
  git -C "$CONTROLES_DIR" checkout -q --detach FETCH_HEAD
fi

if [ ! -d "$SRC_DIR/.git" ]; then
  git clone "$MOONLIGHT_REPO" "$SRC_DIR"
fi
PATCHES_SHA=$(cat "$TV_DIR"/patches/*.patch | sha256sum)
if [ "$(git -C "$SRC_DIR" rev-parse HEAD)" != "$MOONLIGHT_COMMIT" ] || [ "$(cat "$SRC_DIR/.git/patches-aplicados" 2>/dev/null)" != "$PATCHES_SHA" ]; then
  # Descarta mudanças locais na cópia de compilação; o que vale são os patches.
  git -C "$SRC_DIR" checkout -f "$MOONLIGHT_COMMIT"
  git -C "$SRC_DIR" submodule update --init --recursive
  git -C "$SRC_DIR" apply "$TV_DIR"/patches/*.patch
  echo "$PATCHES_SHA" > "$SRC_DIR/.git/patches-aplicados"
fi

cp "$TV_DIR"/icones/{icon,icon_large,splash}.png "$SRC_DIR/deploy/webos/"

OPUS_DIR=$SRC_DIR/build/webos-easy_build/ext_opus-prefix/src
mkdir -p "$OPUS_DIR"
baixar "$OPUS_URL" "$OPUS_SHA256" "$OPUS_DIR/opus-1.4.tar.gz"

cd "$SRC_DIR"
PATH=$BUILD_DIR/ares/usr/bin:$PATH CI=1 \
  GAMECONTROLLERDB=$CONTROLES_DIR/gamecontrollerdb.txt \
  TOOLCHAIN_FILE=$SDK_DIR/share/buildroot/toolchainfile.cmake \
  ./scripts/webos/easy_build.sh -DCMAKE_BUILD_TYPE="${BUILD_TYPE:-Debug}"

cp dist/*.ipk "$BUILD_DIR/dist/"
ls -l "$BUILD_DIR/dist"
