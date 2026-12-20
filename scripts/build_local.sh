#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_ROOT"

export PATH="$HOME/.local/bin:$PATH"
export ZEPHYR_TOOLCHAIN_VARIANT="${ZEPHYR_TOOLCHAIN_VARIANT:-zephyr}"
export ZEPHYR_SDK_INSTALL_DIR="${ZEPHYR_SDK_INSTALL_DIR:-$HOME/zephyr-sdk-0.16.8}"

ZMK_CONFIG_DIR="$REPO_ROOT/config"
OUT_DIR="$REPO_ROOT/firmware"
mkdir -p "$OUT_DIR"

build_left() {
  echo "=== Building uollp_left ==="
  west build -s zmk/app -d build/left -b seeeduino_xiao_ble -S studio-rpc-usb-uart -- \
    -DSHIELD=uollp_left \
    -DZMK_CONFIG="$ZMK_CONFIG_DIR"
  cp build/left/zephyr/zmk.uf2 "$OUT_DIR/uollp_left.uf2"
  echo "Output: $OUT_DIR/uollp_left.uf2"
}

build_right() {
  echo "=== Building uollp_right ==="
  west build -s zmk/app -d build/right -b seeeduino_xiao_ble -- \
    -DSHIELD=uollp_right \
    -DZMK_CONFIG="$ZMK_CONFIG_DIR"
  cp build/right/zephyr/zmk.uf2 "$OUT_DIR/uollp_right.uf2"
  echo "Output: $OUT_DIR/uollp_right.uf2"
}

build_reset() {
  echo "=== Building settings_reset (xiao_reset) ==="
  west build -s zmk/app -d build/reset -b seeeduino_xiao_ble -- \
    -DSHIELD=settings_reset \
    -DZMK_CONFIG="$ZMK_CONFIG_DIR"
  cp build/reset/zephyr/zmk.uf2 "$OUT_DIR/xiao_reset.uf2"
  echo "Output: $OUT_DIR/xiao_reset.uf2"
}

TARGET="${1:-split}"
case "$TARGET" in
  split)
    build_left
    build_right
    ;;
  left)
    build_left
    ;;
  right)
    build_right
    ;;
  reset)
    build_reset
    ;;
  all)
    build_left
    build_right
    build_reset
    ;;
  *)
    echo "Usage: $0 [split|left|right|reset|all]" >&2
    exit 1
    ;;
esac
