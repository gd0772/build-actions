#!/bin/bash
# Build dependencies for coolsnowwolf/lede on ubuntu-24.04
# (replaces the old dependency lists, which install python2.7 and fail on 24.04)
set -e; apt_retry() { local limit="$1"; shift; local i; for i in 1 2 3; do timeout --foreground "${limit}s" "$@" && return 0; echo "::warning::apt failed or timed out (attempt $i/3), retrying"; sudo dpkg --configure -a || true; sleep $((i*10)); done; return 1; }
sudo rm -rf /usr/share/dotnet /usr/local/lib/android /opt/ghc /opt/hostedtoolcache/CodeQL || true
sudo docker image prune --all --force || true
apt_retry 180 sudo -E apt-get -o Acquire::Retries=3 -o Acquire::http::Timeout=15 -o Acquire::https::Timeout=15 update
apt_retry 600 sudo -E apt-get -o Acquire::Retries=3 -o Acquire::http::Timeout=15 -o Acquire::https::Timeout=15 install -y ack antlr3 asciidoc autoconf automake autopoint binutils bison build-essential bzip2 ccache clang cmake cpio curl device-tree-compiler flex gawk gcc-multilib g++-multilib gettext genisoimage git gperf haveged help2man intltool libc6-dev-i386 libelf-dev libfuse-dev libglib2.0-dev libgmp3-dev libltdl-dev libmpc-dev libmpfr-dev libncurses-dev libpython3-dev libreadline-dev libssl-dev libtool llvm lrzsz msmtp ninja-build p7zip p7zip-full patch pkgconf python3 python3-pyelftools python3-setuptools qemu-utils rsync scons squashfs-tools subversion swig texinfo uglifyjs upx-ucl unzip vim wget xmlto xxd zlib1g-dev
sudo -E apt-get -o Acquire::Retries=3 -o Acquire::http::Timeout=15 -o Acquire::https::Timeout=15 autoremove --purge || true
sudo -E apt-get -o Acquire::Retries=3 -o Acquire::http::Timeout=15 -o Acquire::https::Timeout=15 clean
sudo timedatectl set-timezone Asia/Shanghai || true
