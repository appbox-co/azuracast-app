#!/bin/sh
# nginx must start 4 workers however many CPU threads the host has (ticket
# 837729): one per thread filled the app's memory on 160-thread hosts.
set -eu
/release/web-prepare.sh >/dev/null 2>&1
nginx
trap 'nginx -s stop' EXIT
sleep 2
workers=$(pgrep -c -P "$(cat /var/run/nginx.pid)" -f '^nginx: worker process')
echo "$workers nginx workers on $(nproc) CPU threads"
[ "$workers" -eq 4 ]
