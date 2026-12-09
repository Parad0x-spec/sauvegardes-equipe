# Git A3 · Contrôle des sauvegardes d’Inscriptions

- URL de notre dépôt GitHub public : https://github.com/Parad0x-spec/sauvegardes-equipe
- Participant 1 · Nom : BOYER · Prénom : Clément · Compte GitHub : Parad0x-spec
- Participant 2 · Nom : BOYER · Prénom : Clément · Compte GitHub : Z3nj1-PDC

Retard dû au comité pédagogique (1 h).
Choix d’être seul sur le TP noté, vu avec Léo Chiron.

Organisation : un seul poste, deux comptes GitHub. Parad0x-spec a le rôle Contrôle,
Z3nj1-PDC le rôle Tests. Chaque commit est créé avec
`git -c user.name=… -c user.email=… commit` et poussé par le compte de son auteur
(remote `origin` pour Parad0x-spec, remote `collab` pour Z3nj1-PDC, une clé SSH par
compte). Travail sur une seule branche, `controle-inscriptions`.

## Partie 1 · Version figée à 11 h 50

### Q1 · Travail avec l’IA

- Consigne donnée et contrainte à préserver : j’ai demandé à l’IA (Claude) une
  modification testable de `scripts/verifier-sauvegardes.sh`, le script lancé par
  `.gitlab-ci.yml` (et non `scripts/check-backups.sh`). Contraintes données : garder les
  trois arguments existants et le format des lignes du rapport ; accepter un quatrième
  argument facultatif, le journal des restaurations ; ne donner GO que si la
  restauration testée a réussi pour l’identifiant exact de la dernière sauvegarde
  d’Inscriptions ; sinon STOP avec une ligne qui dit pourquoi (ABSENTE, ECHEC, ou
  NON VERIFIEE sans journal). Je lui ai aussi demandé le fichier
  `tests/test-restaurations.sh` avec les trois cas de l’énoncé.
- Proposition retenue ou corrigée, test exécuté et résultat observé :
  - Avant tout changement, `bash tests/test-controle.sh` échouait sur mon Mac
    (`awk: syntax error at source line 23`, code 2). Hypothèse : l’awk de macOS
    (BSD, version 20200816) ne lit pas l’opérateur `?:` sans parenthèses dans un
    `printf`. Vérification : avec les seules parenthèses (a922708), le même test
    passe (3 cas OK, code 0). Hypothèse confirmée, correctif gardé à part.
  - Le fichier de test proposé a été lancé d’abord sur la base : échec attendu
    (message d’usage, code 1), car le script refusait le 4e argument.
  - Le contrôle proposé a été relu avec `git diff --cached` et retenu tel quel, puis
    rejoué : résultats en Q3.

### Q2 · Commits et pull request

- Z3nj1-PDC · c92c2b9 « Décrire les trois cas de restauration d'Inscriptions » :
  ajoute `tests/test-restaurations.sh` (27 lignes) : pour chaque journal, le code de
  sortie, la ligne d’explication sur Inscriptions et la ligne GO ou STOP. Commité seul
  et avant le contrôle pour observer l’échec sur la base, puis rejouer les tests sur le
  changement de l’autre compte.
- Parad0x-spec · a922708 « Rendre le verdict du rapport lisible par l'awk de macOS » :
  une ligne, parenthèses autour de `succes == nombre ? "GO" : "STOP"`. Isolé parce que
  c’est une correction de portabilité sans changement de comportement.
- Parad0x-spec · 1a7ba6b « Vérifier la restauration d'Inscriptions pour l'identifiant
  sauvegardé » : 4e argument facultatif et lisible, mémorisation de l’identifiant de la
  dernière sauvegarde, recherche de la restauration du même environnement et du même
  identifiant, verdict GO seulement si elle est OK (+49/−6).
- Parad0x-spec · 51b7a9b « Ajouter Inscriptions aux services de production » : ajoute
  `inscriptions` à `config/services-production.txt`. Séparé, parce que c’est ce
  changement qui fait passer la production en STOP sans preuve de restauration.
- Lien de notre pull request : https://github.com/Parad0x-spec/sauvegardes-equipe/pull/1 (fusion par merge commit, sans squash)
- Retour reçu ou contrôle réellement rejoué en revue : Z3nj1-PDC a rejoué
  `restaurations-absentes.tsv` sur 51b7a9b : « inscriptions : restauration ABSENTE pour
  INS-20261209-001 », STOP, code 1 ; la preuve sur INS-20261208-001 n’est pas prise pour
  la sauvegarde du jour. Remarque de revue : le job `controle_sauvegardes` de
  `.gitlab-ci.yml` n’a pas de 4e argument et donnera STOP (NON VERIFIEE).

### Q3 · Décision de livraison

- SHA du code testé avant la rédaction de cette réponse : 51b7a9b
- Commandes, journaux, verdicts et codes de sortie :
  - `bash tests/test-controle.sh` : 3 cas OK, code 0
  - `bash tests/test-restaurations.sh` : 3 cas OK, code 0
  - `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-ok.tsv` :
    `inscriptions : restauration OK pour INS-20261209-001 (03:06)`, `GO : 3/3 sauvegardes OK (production)`, code 0
  - même commande avec `journaux/restaurations-absentes.tsv` :
    `inscriptions : restauration ABSENTE pour INS-20261209-001`, `STOP : 3/3 sauvegardes OK (production)`, code 1
  - même commande avec `journaux/restaurations-echec.tsv` :
    `inscriptions : restauration ECHEC pour INS-20261209-001 (03:06)`, `STOP : 3/3 sauvegardes OK (production)`, code 1
- Décision GO ou STOP et preuve éventuellement manquante : GO pour livrer 51b7a9b, les
  trois journaux donnent le verdict attendu et les tests historiques passent toujours.
  Pour la production, le contrôle ne donne GO qu’avec une restauration OK de
  INS-20261209-001. Vérification suivante : ajouter `tests/test-restaurations.sh` au
  job `tests_controle` et passer le journal des restaurations au job
  `controle_sauvegardes` de `.gitlab-ci.yml`.
