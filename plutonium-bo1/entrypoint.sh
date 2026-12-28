#!/bin/bash
cd /home/container || exit 1

# Fetch the latest updater and update Plutonium
/checkupdater.sh

# Output Current Wine Version
wine --version

export WINEDEBUG=fixme-all

# Replace Startup Variables
MODIFIED_STARTUP=`eval echo $(echo ${STARTUP} | sed -e 's/{{/${/g' -e 's/}}/}/g')`
# Print it without the server key and passwords, as anyone with console access can read this
echo "Running $(echo "${MODIFIED_STARTUP}" | sed -E 's/(\+set (key|[A-Za-z_]*password)) +[^ ]+/\1 [hidden]/gI')"

# Wine wraps console output at 80 columns when the terminal has no size
stty cols 500 rows 50 2>/dev/null || true

# Run the Server
( cd /home/container/Plutonium && exec xvfb-run wine ${MODIFIED_STARTUP} )
