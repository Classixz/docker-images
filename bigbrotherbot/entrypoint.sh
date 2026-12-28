#!/bin/bash
cd /home/container || exit 1

export TZ="${TZ:-UTC}"
INTERNAL_IP=$(ip route get 1 | awk '{print $(NF-2); exit}')
export INTERNAL_IP

python --version

# Extra modules for this server, if it lists any
if [ -f requirements.txt ]; then
	pip install --user --disable-pip-version-check -r requirements.txt
fi

# Turn {{VARIABLE}} into ${VARIABLE} and expand it
MODIFIED_STARTUP=$(eval echo "$(echo "${STARTUP}" | sed -e 's/{{/${/g' -e 's/}}/}/g')")
echo ":/home/container$ ${MODIFIED_STARTUP}"

# exec, so that stopping the server reaches the bot
exec env ${MODIFIED_STARTUP}
