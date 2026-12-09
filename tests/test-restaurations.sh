#!/usr/bin/env bash
set -eu

controle=scripts/verifier-sauvegardes.sh
inventaire=config/services-production.txt
journal=journaux/nuit.tsv

code=0
resultat=$(bash "$controle" "$inventaire" "$journal" production journaux/restaurations-ok.tsv) || code=$?
[[ "$code" -eq 0 ]]
printf '%s\n' "$resultat" | grep -Fxq 'inscriptions : restauration OK pour INS-20261209-001 (03:06)'
printf '%s\n' "$resultat" | grep -Fxq 'GO : 3/3 sauvegardes OK (production)'
printf 'OK : la restauration réussie de la bonne sauvegarde donne GO.\n'

code=0
resultat=$(bash "$controle" "$inventaire" "$journal" production journaux/restaurations-absentes.tsv) || code=$?
[[ "$code" -eq 1 ]]
printf '%s\n' "$resultat" | grep -Fxq 'inscriptions : restauration ABSENTE pour INS-20261209-001'
printf '%s\n' "$resultat" | grep -Fxq 'STOP : 3/3 sauvegardes OK (production)'
printf 'OK : une preuve sur un autre identifiant donne STOP.\n'

code=0
resultat=$(bash "$controle" "$inventaire" "$journal" production journaux/restaurations-echec.tsv) || code=$?
[[ "$code" -eq 1 ]]
printf '%s\n' "$resultat" | grep -Fxq 'inscriptions : restauration ECHEC pour INS-20261209-001 (03:06)'
printf '%s\n' "$resultat" | grep -Fxq 'STOP : 3/3 sauvegardes OK (production)'
printf 'OK : une restauration échouée donne STOP.\n'
