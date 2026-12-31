#!/bin/sh
# The ports AzuraCast may give new stations must all be mapped to the app: the
# longest run of consecutive ports in AZURACAST_STATION_PORTS.
set -eu
check() {
    actual=$(AZURACAST_STATION_PORTS=$2 AUTO_ASSIGN_PORT_MIN=1 AUTO_ASSIGN_PORT_MAX=2 bash -c '
        . /usr/local/bin/station_port_range.sh >/dev/null
        declare -p | sed -n "s/^declare -x AUTO_ASSIGN_PORT_M[AI][NX]=//p" | tr -d "\"" | sort -n | paste -sd-')
    echo "$1: $actual"
    [ "$actual" = "$3" ] || { echo "expected $3" >&2; exit 1; }
}
ports() { seq -s, "$1" "$2"; }

check 'new install' "$(ports 14000 14099)" 14000-14099
check 'extra ports in a later block' "$(ports 11000 11019),$(ports 15000 15079)" 15000-15079
check 'extra ports in an earlier block' "$(ports 21848 21867),$(ports 18225 18304)" 18225-18304
check 'extra ports next to the old block' "$(ports 14545 14564),$(ports 14565 14644)" 14545-14644
check 'extra ports below the old block' "$(ports 14100 14119),$(ports 14020 14099)" 14020-14119
check 'no port list' '' 1-2
check 'port variables not filled in' '%PORTS|0.EXTERNAL%,%PORTS|1.EXTERNAL%' 1-2

# my_init must set the range before it saves the environment for cron.
awk '/station_port_range\.sh/ {range = NR} /^declare -p/ {saved = NR} END {exit !(range && range < saved)}' /usr/local/bin/my_init
