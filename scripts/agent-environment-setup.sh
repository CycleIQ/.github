#!/bin/bash
# CycleIQ agent environment setup (CycleIQ/.github#8). Runs as root from the
# directory holding the repo checkouts. Safe to re-run.
set -euo pipefail

IDF_VERSION=v6.0.1
IDF_DIR=/opt/esp-idf

# Host Python tools: one pinned clang-format for every repo, cantools, bleak.
python3 -m pip install --quiet --root-user-action=ignore \
  "clang-format==21.1.8" "cantools==45.3.1" "bleak==3.1.0"

# Clang ASan/UBSan runtime, so the sanitizer host tests (peak, bldc) link
# with clang 18 as well as gcc (CycleIQ/.github#16).
export DEBIAN_FRONTEND=noninteractive
apt-get update -q > /tmp/apt-get.log 2>&1 \
  && apt-get install -y -q --no-install-recommends libclang-rt-18-dev \
    >> /tmp/apt-get.log 2>&1 \
  || { tail -40 /tmp/apt-get.log; exit 1; }

# ESP-IDF v6.0.1 for the ESP32-P4 (app) and ESP32-C6 (ESP-Hosted).
if [ ! -d "$IDF_DIR/.git" ]; then
  git clone -q -b "$IDF_VERSION" --depth 1 --recurse-submodules \
    --shallow-submodules https://github.com/espressif/esp-idf.git "$IDF_DIR"
fi
"$IDF_DIR/install.sh" esp32p4,esp32c6 > /tmp/idf-install.log 2>&1 \
  || { tail -40 /tmp/idf-install.log; exit 1; }

# Submodules: the repos still use SSH URLs, which don't work here.
for repo in peak bldc; do
  if [ -d "$repo" ]; then
    git -C "$repo" -c url."https://github.com/".insteadOf="git@github.com:" \
      submodule update --init --depth 1
  fi
done

# ARM GCC 7-2018-q2, the version bldc's CI uses (lands in bldc/tools/).
if [ -d bldc ] && \
   [ ! -x bldc/tools/gcc-arm-none-eabi-7-2018-q2-update/bin/arm-none-eabi-gcc ]
then
  make -C bldc arm_sdk_install > /tmp/arm-sdk-install.log 2>&1 \
    || { tail -20 /tmp/arm-sdk-install.log; exit 1; }
fi

echo "CycleIQ setup done"
