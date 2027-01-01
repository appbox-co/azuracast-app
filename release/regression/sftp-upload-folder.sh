#!/bin/sh
# After start-up SFTPGo must have an upload folder on the stations disk (ticket
# 837729). On Appbox /tmp is an empty tmpfs: without a folder every upload
# fails, and a folder there puts uploads in the app's memory.
set -eu
/etc/my_init.d/00_appbox.sh >/dev/null 2>&1 || true
folder=$(sed -n 's/^SFTPGO_COMMON__TEMP_PATH=//p' /var/azuracast/sftpgo/env.d/common.env)
case "$folder" in
    /var/azuracast/stations/*) ;;
    *) echo "SFTP uploads go to '$folder', not the stations disk" >&2; exit 1 ;;
esac
gosu azuracast test -w "$folder" || { echo "$folder is missing or not writable" >&2; exit 1; }
echo "SFTP uploads go to $folder"
