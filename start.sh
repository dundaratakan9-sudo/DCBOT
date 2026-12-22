#!/bin/sh
set -eu
umask 077
if [ "$(id -u)" = 0 ]; then
    # Railway mounts a volume after the image is built. Limit ownership to this app's directory.
    chown tinibot:tinibot /data
    export HOME=/home/tinibot
    exec gosu tinibot "$@"
fi
exec "$@"
