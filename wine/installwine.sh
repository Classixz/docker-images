#!/bin/bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
dpkg --add-architecture i386
apt-get update
apt-get install -y --no-install-recommends ca-certificates wget

# WineHQ repository for Ubuntu 24.04 (noble)
mkdir -pm755 /etc/apt/keyrings
wget -nv -O /etc/apt/keyrings/winehq-archive.key https://dl.winehq.org/wine-builds/winehq.key
wget -nv -P /etc/apt/sources.list.d/ https://dl.winehq.org/wine-builds/ubuntu/dists/noble/winehq-noble.sources
apt-get update

apt-get install -y --install-recommends winehq-stable
apt-get install -y winbind xvfb xauth cabextract

wine --version

wget -nv -O /usr/sbin/winetricks https://raw.githubusercontent.com/Winetricks/winetricks/master/src/winetricks
chmod a+x /usr/sbin/winetricks

apt-get clean
rm -rf /var/lib/apt/lists/*
