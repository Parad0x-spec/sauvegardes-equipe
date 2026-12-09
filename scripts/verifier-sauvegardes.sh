#!/usr/bin/env bash
set -u

if [[ $# -lt 3 || $# -gt 4 ]]; then
    printf 'Usage : bash %s INVENTAIRE JOURNAL ENVIRONNEMENT [RESTAURATIONS]\n' "$0" >&2
    exit 2
fi

inventaire=$1
journal=$2
environnement=$3
restaurations=${4:-}
if [[ ! -r "$inventaire" || ! -r "$journal" ]]; then
    printf 'Inventaire ou journal illisible.\n' >&2
    exit 2
fi
if [[ -n "$restaurations" && ! -r "$restaurations" ]]; then
    printf 'Journal des restaurations illisible.\n' >&2
    exit 2
fi

fichiers=("$inventaire" "$journal")
if [[ -n "$restaurations" ]]; then
    fichiers+=("$restaurations")
fi

awk -F '\t' -v environnement="$environnement" \
    -v restaurations="$restaurations" -v a_restaurer="inscriptions" '
    FILENAME == ARGV[1] {
        if ($0 != "" && !($0 in attendu)) {
            attendu[$0] = 1
            ordre[++nombre] = $0
        }
        next
    }

    restaurations != "" && FILENAME == restaurations {
        if ($2 == environnement && $3 == a_restaurer) {
            cle = $3 SUBSEP $4
            if (!(cle in r_heure) || $1 >= r_heure[cle]) {
                r_heure[cle] = $1
                r_statut[cle] = $5
            }
        }
        next
    }

    $3 in attendu && $2 == environnement {
        if (!($3 in heure) || $1 >= heure[$3]) {
            heure[$3] = $1
            statut[$3] = $4
            identifiant[$3] = $5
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

        restauration_ok = 1
        if (a_restaurer in attendu && statut[a_restaurer] == "OK") {
            id = identifiant[a_restaurer]
            cle = a_restaurer SUBSEP id
            if (restaurations == "") {
                printf "%s : restauration NON VERIFIEE pour %s (aucun journal des restaurations)\n", a_restaurer, id
                restauration_ok = 0
            } else if (!(cle in r_statut)) {
                printf "%s : restauration ABSENTE pour %s\n", a_restaurer, id
                restauration_ok = 0
            } else if (r_statut[cle] != "OK") {
                printf "%s : restauration %s pour %s (%s)\n", a_restaurer, r_statut[cle], id, r_heure[cle]
                restauration_ok = 0
            } else {
                printf "%s : restauration OK pour %s (%s)\n", a_restaurer, id, r_heure[cle]
            }
        }

        go = (succes == nombre && restauration_ok)
        printf "%s : %d/%d sauvegardes OK (%s)\n",
            (go ? "GO" : "STOP"), succes, nombre, environnement
        exit (go ? 0 : 1)
    }
' "${fichiers[@]}"
