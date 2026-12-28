# Serveur de test open.mp · Noël HD

Huit décorations animées pour GTA San Andreas. Le dépôt contient les modèles, les textures, le script compilé et sa source Pawn. Il s’ajoute à une installation open.mp existante. Le serveur et le gamemode restent à fournir séparément.

## Installation

1. Arrête le serveur. Sauvegarde sa configuration et les éventuels anciens fichiers du pack.
2. Télécharge [le dépôt en ZIP](https://github.com/Xgoldtaz/Serv-test-open-mp/archive/refs/heads/main.zip). Copie le contenu du dossier extrait à côté de ton `omp-server` et de ton `config.json`. Si tu utilises un dossier de modèles personnalisé, place les fichiers de `models/` dans celui-ci.
3. Lance `python configurer.py` avec Python 3. Le script sauvegarde le fichier d’origine, active les modèles et ajoute `filterscripts/noel` à `pawn.side_scripts`. Il conserve le gamemode, les autres scripts et les paramètres RCON. Si tu préfères le faire à la main, consulte [la notice](Installation.txt) et la [configuration officielle](https://open.mp/docs/server/config.json).
4. Vérifie que les IDs ci-dessous sont libres. Les modèles sont enregistrés par le script, sans doublon dans artconfig.txt. Redémarre le serveur et vérifie le message `[Noel]` dans la console.
5. Connecte un client compatible avec les modèles personnalisés. Le menu `/noel` est réservé aux admins RCON. Configure tes accès en local. Ne publie jamais ton config.json ni sa sauvegarde.

## Catalogue

Ouvre `Catalogue-Noel-HD.html` localement dans un navigateur compatible WebGL 2.

| Modèle | Commande | ID |
| --- | --- | --- |
| Comète | `/noel add 1` | -18502 |
| Flocon | `/noel add 2` | -18503 |
| Sapin | `/noel add 3` | -18504 |
| Couronne | `/noel add 4` | -18505 |
| Aurore | `/noel add 5` | -18506 |
| Cascade | `/noel add 6` | -18507 |
| Zénith | `/noel add 7` | -18508 |
| Duo | `/noel add 8` | -18509 |

Tu peux aussi utiliser le nom, par exemple `/noel add aurore`. Déplace l’objet et valide avec la disquette. Utilise `/noel edit`, `/noel del`, `/noel list` et `/noel cancel`. Conserve `scriptfiles/noel.db` lors des mises à jour.

Les modèles sont globaux. Aucun emplacement n’est imposé au premier démarrage. Teste un placement et sa persistance après redémarrage avant d’équiper toute la carte.
