#!/bin/bash
echo "Checking for updates..."

dir=/home/container/updater
archive="$dir/latestupdater.tar.gz"
mkdir -p "$dir"

if [ "$(uname -m)" != "x86_64" ]; then
	echo "Only x86_64 is supported"
	exit 1
fi

# If GitHub is unreachable, keep using the updater from the last start.
if wget -q -O "$archive" https://github.com/mxve/plutonium-updater.rs/releases/latest/download/plutonium-updater-x86_64-unknown-linux-gnu.tar.gz; then
	tar -xf "$archive" -C "$dir"
else
	echo "Could not download the updater, using the existing one"
fi
rm -f "$archive"

chmod +x "$dir/plutonium-updater"
"$dir/plutonium-updater" -d /home/container/Plutonium
