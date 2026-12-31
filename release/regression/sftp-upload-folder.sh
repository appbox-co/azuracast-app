#!/bin/sh
# SFTPGo's upload folder must exist after start-up even when /tmp starts out
# empty, as it does on Appbox (ticket 837729). Without it every upload fails.
set -eu
folder=$(php -r 'echo json_decode(file_get_contents("/var/azuracast/sftpgo/sftpgo.json"))->common->temp_path;')
rm -rf "$folder"
/etc/my_init.d/00_appbox.sh >/dev/null 2>&1 || true
gosu azuracast test -w "$folder" || { echo "$folder is missing or not writable" >&2; exit 1; }
echo "$folder is there for uploads"
