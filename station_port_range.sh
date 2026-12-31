#!/bin/bash
# Sourced by my_init before anything else reads the environment.
#
# AZURACAST_STATION_PORTS lists every station port Appbox maps to this app. An
# app updated from a version with fewer ports keeps its old block and gets the
# rest in a second one, so "first to last" can cover ports that belong to other
# apps. AzuraCast only takes a range for new stations: give it the longest run
# of consecutive ports in the list. Existing stations keep the ports they have.

station_port_range() {
    local port start= end= best_start= best_end=
    while read -r port; do
        if [[ -n "$end" && "$port" -eq $((end + 1)) ]]; then
            end=$port
        else
            start=$port
            end=$port
        fi
        if [[ -z "$best_start" || $((end - start)) -gt $((best_end - best_start)) ]]; then
            best_start=$start
            best_end=$end
        fi
    done < <(tr ',' '\n' <<< "${AZURACAST_STATION_PORTS:-}" | grep -xE '[0-9]{1,5}' | sort -nu)

    if [[ -n "$best_start" ]]; then
        export AUTO_ASSIGN_PORT_MIN=$best_start AUTO_ASSIGN_PORT_MAX=$best_end
        echo "New stations use ports ${best_start}-${best_end}."
    fi
}

station_port_range
unset -f station_port_range
