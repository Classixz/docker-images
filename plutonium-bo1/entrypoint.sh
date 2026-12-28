#!/bin/bash
cd /home/container || exit 1

# Fetch the latest updater and update Plutonium
/checkupdater.sh

# Output Current Wine Version
wine --version

export WINEDEBUG=fixme-all

# Replace Startup Variables
MODIFIED_STARTUP=`eval echo $(echo ${STARTUP} | sed -e 's/{{/${/g' -e 's/}}/}/g')`
echo "Running ${MODIFIED_STARTUP}"

# Run the Server
( cd /home/container/Plutonium && exec xvfb-run wine ${MODIFIED_STARTUP} )
