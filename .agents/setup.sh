#!/usr/bin/env bash
set -euo pipefail

sed -i '/case \$- in/,/esac/d' ~/.bashrc 2>/dev/null || true

if ! dpkg -s ninja-build device-tree-compiler dfu-util gcc-multilib >/dev/null 2>&1; then
  sudo DEBIAN_FRONTEND=noninteractive apt-get update
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    git cmake ninja-build gperf ccache dfu-util device-tree-compiler wget \
    python3-dev python3-pip python3-setuptools python3-tk python3-wheel \
    xz-utils file make gcc gcc-multilib g++-multilib libsdl2-dev libmagic1
fi

grep -qxF 'export PATH="$HOME/.local/bin:$PATH"' ~/.bashrc || echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
grep -qxF 'export ZEPHYR_TOOLCHAIN_VARIANT=zephyr' ~/.bashrc || echo 'export ZEPHYR_TOOLCHAIN_VARIANT=zephyr' >> ~/.bashrc
grep -qxF 'export ZEPHYR_SDK_INSTALL_DIR="$HOME/zephyr-sdk-0.16.8"' ~/.bashrc || echo 'export ZEPHYR_SDK_INSTALL_DIR="$HOME/zephyr-sdk-0.16.8"' >> ~/.bashrc

export PATH="$HOME/.local/bin:$PATH"
export ZEPHYR_TOOLCHAIN_VARIANT=zephyr
export ZEPHYR_SDK_INSTALL_DIR="$HOME/zephyr-sdk-0.16.8"

command -v west >/dev/null 2>&1 || pip3 install --user -U west
python3 -c "import pkg_resources" >/dev/null 2>&1 || pip3 install --user "setuptools<82"

[ -d .west ] || west init -l config
if [ ! -d zephyr ] || [ ! -d zmk ] || [ ! -d zmk-keyboard-uollp ]; then
  west update --narrow -o=--depth=1
fi
west zephyr-export
pip3 install --user -q -r zephyr/scripts/requirements.txt

if [ ! -d "$HOME/zephyr-sdk-0.16.8" ]; then
  (
    cd "$HOME"
    wget -q https://github.com/zephyrproject-rtos/sdk-ng/releases/download/v0.16.8/zephyr-sdk-0.16.8_linux-x86_64_minimal.tar.xz
    tar xf zephyr-sdk-0.16.8_linux-x86_64_minimal.tar.xz
    rm -f zephyr-sdk-0.16.8_linux-x86_64_minimal.tar.xz
    "$HOME/zephyr-sdk-0.16.8/setup.sh" -t arm-zephyr-eabi -h -c
  )
fi

mkdir -p .git/info
for entry in ".west/" "build/" "modules/" "zephyr/" "zmk/" "zmk-keyboard-uollp/"; do
  grep -qxF "$entry" .git/info/exclude 2>/dev/null || echo "$entry" >> .git/info/exclude
done
