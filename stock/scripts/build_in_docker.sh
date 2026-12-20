#!/usr/bin/env bash
# Jalan DI DALAM container ubuntu:18.04, source TWRP di /src
set -eo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends \
  git curl ca-certificates gnupg flex bison gperf build-essential zip unzip zlib1g-dev \
  gcc-multilib g++-multilib libc6-dev-i386 lib32ncurses5-dev x11proto-core-dev libx11-dev \
  lib32z-dev libgl1-mesa-dev libxml2-utils xsltproc fontconfig python openjdk-8-jdk \
  bc cpio rsync libssl-dev lzop liblz4-tool xz-utils libncurses5 libncurses5-dev \
  bsdmainutils file xxd
git config --global --add safe.directory '*' || true
export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
export PATH="$JAVA_HOME/bin:$PATH"
export LC_ALL=C
export ALLOW_MISSING_DEPENDENCIES=true
cd /src
set +e
# shellcheck disable=SC1091
source build/envsetup.sh
lunch omni_x9mini-eng || { echo "ERR: lunch gagal"; exit 1; }
set -e
make -j"$(nproc)" recoveryimage
ls -l out/target/product/x9mini/recovery.img
