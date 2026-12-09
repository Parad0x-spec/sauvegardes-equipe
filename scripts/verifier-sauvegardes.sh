#!/usr/bin/env bash
set -u

if [[ $# -ne 3 ]]; then
    printf 'Usage : bash %s INVENTAIRE JOURNAL ENVIRONNEMENT\n' "$0" >&2
    exit 2
fi

inventaire=$1
journal=$2
environnement=$3
if [[ ! -r "$inventaire" || ! -r "$journal" ]]; then
    printf 'Inventaire ou journal illisible.\n' >&2
    exit 2
fi

awk -F '\t' -v environnement="$environnement" '
    FILENAME == ARGV[1] {
        if ($0 != "" && !($0 in attendu)) {
            attendu[$0] = 1
            ordre[++nombre] = $0
        }
        next
    }

    $3 in attendu && $2 == environnement {
        if (!($3 in heure) || $1 >= heure[$3]) {
            heure[$3] = $1
            statut[$3] = $4
        }
    }

    END {
        if (nombre == 0) {
            print "Inventaire vide." > "/dev/stderr"
            exit 2
        }
        for (i = 1; i <= nombre; i++) {
            service = ordre[i]
            if (service in statut) {
                printf "%s : %s (%s)\n", service, statut[service], heure[service]
                if (statut[service] == "OK") {
                    succes++
                }
            } else {
                printf "%s : ABSENT\n", service
            }
        }
        printf "%s : %d/%d sauvegardes OK (%s)\n",
            (succes == nombre ? "GO" : "STOP"), succes, nombre, environnement
        exit (succes == nombre ? 0 : 1)
    }
' "$inventaire" "$journal"
