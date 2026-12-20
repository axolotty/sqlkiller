# 🗡️ sqlkiller - Suppresseur de requêtes SQL trop longues

![Bash](https://img.shields.io/badge/Bash-4%2B-informational?style=for-the-badge)
![MySQL](https://img.shields.io/badge/MySQL-MariaDB-4479A1?style=for-the-badge)
![systemd](https://img.shields.io/badge/systemd-service-green?style=for-the-badge)
![Licence](https://img.shields.io/badge/Licence-Unlicense-green?style=for-the-badge)

Script Bash qui tue les requêtes `SELECT` MySQL/MariaDB trop longues, en un passage ou en continu avec systemd. Remplace aussi l'ancien dépôt `killersql`.

## Prérequis

- Bash 4+ et un client `mysql` ou `mariadb`
- Un utilisateur SQL qui voit et tue les requêtes des autres : `PROCESS` et `CONNECTION ADMIN` (MariaDB 10.5+), `CONNECTION_ADMIN` (MySQL 8), `SUPER` sur les versions plus anciennes

## Installation

```bash
git clone https://github.com/axolotty/sqlkiller.git
cd sqlkiller
sudo install -m 755 sqlquerykiller.sh /etc/sqlquerykiller.sh
sudo install -m 600 sqlkiller.cnf.example /etc/sqlkiller.cnf
sudo nano /etc/sqlkiller.cnf    # hôte, utilisateur, mot de passe
```

Le mot de passe reste dans ce fichier, lisible par root seul : il n'apparaît ni dans le script, ni dans la liste des processus.

> **Mise à jour depuis l'ancienne version :** les variables `host`, `user`, `password` et `port` du script n'existent plus. Reporte-les dans `/etc/sqlkiller.cnf`, et réinstalle aussi le fichier `.service`.

## Utilisation

```bash
sudo /etc/sqlquerykiller.sh 150          # un seul passage, seuil de 150 s
sudo /etc/sqlquerykiller.sh --loop 150   # en continu, toutes les 10 s
```

`SQLKILLER_CNF=/chemin/fichier.cnf` permet d'utiliser un autre fichier de connexion.

### En service

```bash
sudo cp requestkillerSQL.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now requestkillerSQL.service
journalctl -u requestkillerSQL -f
```

Le seuil du service est de 180 s : il se change dans la ligne `ExecStart`. Seules les requêtes tuées et les erreurs sont journalisées.

## Licence

Domaine public ([Unlicense](LICENSE)).
