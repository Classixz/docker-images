#!/bin/bash
cd /home/container || exit 1

export TZ="${TZ:-UTC}"
INTERNAL_IP=$(ip route get 1 | awk '{print $(NF-2); exit}')
export INTERNAL_IP

python --version

# Modules the image does not have yet, if the bot lists any
if [ -f requirements.txt ]; then
	pip install --user --quiet --disable-pip-version-check -r requirements.txt
fi

# Turn {{VARIABLE}} into ${VARIABLE} and expand it
MODIFIED_STARTUP=$(eval echo "$(echo "${STARTUP}" | sed -e 's/{{/${/g' -e 's/}}/}/g')")
echo ":/home/container$ ${MODIFIED_STARTUP}"

# The first process of a container ignores stop signals it does not handle, so this
# script stays in front: it passes them on and waits until the bot has shut down.
stopping=''
stop() {
	stopping=1
	kill -TERM -- -1 2>/dev/null
}
trap stop TERM INT

while :; do
	env ${MODIFIED_STARTUP} <&0 &
	bot=$!
	# a signal interrupts wait, so wait again until the bot is really gone
	while :; do
		wait "$bot"
		code=$?
		kill -0 "$bot" 2>/dev/null || break
	done
	# 221 is the bot's !restart
	[ -z "$stopping" ] && [ "$code" -eq 221 ] || break
	echo "Restarting the bot"
done

if [ -n "$stopping" ]; then
	# with --restart the bot runs under a second process that stops first
	while kill -0 -- -1 2>/dev/null; do sleep 0.2; done
	exit 0
fi
echo "The bot ended by itself, exit code $code"
exit "$code"
