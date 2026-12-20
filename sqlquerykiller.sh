#!/bin/bash
# Tue les requêtes SELECT MySQL/MariaDB trop longues.
#
#   sqlquerykiller.sh 150          un seul passage, seuil de 150 s
#   sqlquerykiller.sh --loop       en continu, seuil de 180 s (service systemd)
#   sqlquerykiller.sh --loop 150   en continu, seuil de 150 s
#
# Connexion : fichier d'options MySQL, /etc/sqlkiller.cnf par défaut
# (SQLKILLER_CNF pour un autre chemin). Voir sqlkiller.cnf.example.

cnf=${SQLKILLER_CNF:-/etc/sqlkiller.cnf}
interval=10
loop=0
if [[ $1 == --loop ]]; then loop=1; shift; set -- "${1:-180}"; fi
seuil=$1

if ! [[ $seuil =~ ^[1-9][0-9]{0,6}$ ]]; then
    echo "Usage : $0 [--loop] SECONDES   (ex. $0 150)" >&2
    exit 2
fi
if [[ ! -r $cnf ]]; then
    echo "Fichier de connexion illisible : $cnf (voir sqlkiller.cnf.example)" >&2
    exit 1
fi
if [[ -n $(find -L "$cnf" -maxdepth 0 -perm /077) ]]; then
    echo "$cnf contient un mot de passe : chmod 600 $cnf" >&2
    exit 1
fi

# Les images et paquets MariaDB récents n'ont plus de commande « mysql ».
client=$(command -v mysql || command -v mariadb) || { echo "Client mysql/mariadb introuvable" >&2; exit 1; }
sql() { "$client" --defaults-extra-file="$cnf" -N -B -e "$1"; }
log() { echo "[$(date '+%F %T')] $*"; }

passage() {
    local ids id
    ids=$(sql "SELECT id FROM information_schema.processlist
               WHERE info LIKE 'SELECT%' AND time >= $seuil AND id <> CONNECTION_ID()") || return 1
    for id in $ids; do
        # La requête peut s'être terminée entre-temps : on continue avec les autres.
        if sql "KILL $id"; then log "KILL $id"; else log "KILL $id impossible"; fi
    done
    [[ -n $ids || $loop == 1 ]] || log "Aucune requête SELECT de $seuil s ou plus"
}

if [[ $loop == 0 ]]; then passage; exit; fi
log "Surveillance démarrée, seuil $seuil s"
while true; do
    passage || log "Interrogation impossible, nouvel essai dans $interval s"
    sleep "$interval"
done
