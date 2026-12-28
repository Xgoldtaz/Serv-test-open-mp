# Open.mp · Balade libre et Noël HD

Le gamemode **Balade** démarre à Pershing Square, Los Santos. Choisis « Spawn » à la connexion. Tu peux te déplacer sans inscription, à pied ou en véhicule. Les fichiers Pawn et AMX sont dans [gamemodes](gamemodes). Le serveur open.mp lui-même doit être installé séparément.

| Commande | Fonction |
| --- | --- |
| `/voiture` ou `/car` | Infernus |
| `/moto` | NRG-500 |
| `/heli` | Maverick |
| `/retirer` | Retirer ton véhicule |
| `/ls`, `/sf`, `/lv` | Aller à Los Santos, San Fierro ou Las Venturas |
| `/jour`, `/nuit` | Régler ton heure personnelle |
| `/aide` | Afficher les commandes |

Pour changer de ville ou demander un véhicule, mets-toi à pied dans un endroit dégagé. Chaque joueur peut avoir un véhicule à la fois. Il disparaît à la déconnexion. Après une mort, tu réapparais dans la dernière ville choisie.

## Installation

1. Arrête le serveur. Sauvegarde sa configuration et les éventuels anciens fichiers du pack.
2. Télécharge [le dépôt en ZIP](https://github.com/Xgoldtaz/Serv-test-open-mp/archive/refs/heads/main.zip). Copie le contenu du dossier extrait à côté de ton `omp-server` et de ton `config.json`. Si tu utilises un dossier de modèles personnalisé, place les fichiers de `models/` dans celui-ci.
3. Lance `python configurer.py` avec Python 3. Le script sauvegarde la configuration, sélectionne **Balade** comme gamemode principal, active les modèles et conserve les autres scripts secondaires. Pour installer uniquement les décorations, utilise `python configurer.py --garder-gamemode`. Sans Python, règle `pawn.main_scripts` sur `["balade 1"]`, retire uniquement `"filterscripts/noel"` de `pawn.side_scripts` et active `artwork.enable` dans [config.json](https://open.mp/docs/server/config.json).
4. Vérifie que les IDs ci-dessous sont libres. Les modèles sont enregistrés par le script, sans doublon dans artconfig.txt. Redémarre le serveur et vérifie les messages `[Balade]` et `[Noel]` dans la console.
5. Connecte un client compatible avec les modèles personnalisés. Le menu `/noel` est ouvert à tous les joueurs (ajout, déplacement et suppression). Pour le réserver aux admins RCON, mets `ADMIN_ONLY` à 1 dans `noel.pwn` et recompile. Configure tes accès en local. Ne publie jamais ton config.json ni sa sauvegarde.

## Chargement des filterscripts

Balade lance `loadfs noel` depuis `OnGameModeInit` si le script est absent. Garde **les deux AMX à jour** et laisse `filterscripts/noel.amx` dans son dossier. Une seconde après le démarrage, vérifie le message `[Balade] noel.amx actif.` dans la console. Un redémarrage de Balade conserve le script déjà chargé.

Pour migrer, serveur arrêté, remplace les deux AMX et relance `python configurer.py`. Le script retire les entrées de Noël de `pawn.side_scripts` quand Balade assure le chargement. Les autres entrées restent en place. Avec `--garder-gamemode` et un autre mode, Noël reste dans la configuration. Garde `scriptfiles/noel.db`.

## Catalogue

Ouvre `Catalogue-Decorations-Sol.html` (les 20 décorations au sol), `Catalogue-Chalets.html` (les 7 chalets) ou `Catalogue-Noel-HD.html` (les décorations) localement dans un navigateur compatible WebGL 2.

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
| Astrale (motif de 12 m, traverse de 24 m) | `/noel add 9` | -18510 |
| Polaire (motif de 12 m, traverse de 24 m) | `/noel add 10` | -18511 |
| Royale (motif de 12 m, traverse de 24 m) | `/noel add 11` | -18512 |
| Boréale (motif de 12 m, traverse de 24 m) | `/noel add 12` | -18513 |
| Filante (motif de 12 m, traverse de 24 m) | `/noel add 13` | -18514 |
| Voûte 10m (2 barres de 24 m) | `/noel add 14` | -18517 |
| Voûte 20m (3 barres de 24 m) | `/noel add 15` | -18518 |
| Voûte 30m (4 barres de 24 m) | `/noel add 16` | -18515 |
| Marché de Noël (arche au sol, cônes solides) | `/noel add 17` | -18516 |
| Chalet de Noël (posé au sol, on peut y entrer) | `/noel add 18` | -18519 et -18690 |
| Chalet vin chaud | `/noel add 19` | -18520 et -18760 |
| Chalet bijoux artisanaux | `/noel add 20` | -18521 et -18761 |
| Chalet crêpes et gaufres | `/noel add 21` | -18522 et -18762 |
| Chalet bougies | `/noel add 22` | -18523 et -18763 |
| Chalet jouets en bois | `/noel add 23` | -18524 et -18764 |
| Chalet fromages et raclette | `/noel add 24` | -18525 et -18765 |
| Bonhomme de neige (au sol) | `/noel add 25` | -18900 |
| Père Noël (au sol) | `/noel add 26` | -18901 |
| Traîneau du Père Noël (au sol) | `/noel add 27` | -18902 |
| Renne (au sol) | `/noel add 28` | -18903 |
| Grand sapin décoré (au sol) | `/noel add 29` | -18904 |
| Sapin lumineux LED (au sol) | `/noel add 30` | -18905 |
| Pile de cadeaux (au sol) | `/noel add 31` | -18906 |
| Cadeau géant lumineux (au sol) | `/noel add 32` | -18907 |
| Boule géante lumineuse (au sol) | `/noel add 33` | -18908 |
| Renne lumineux LED (au sol) | `/noel add 34` | -18909 |
| Étoile géante lumineuse (au sol) | `/noel add 35` | -18910 |
| Casse-noisette géant (au sol) | `/noel add 36` | -18911 |
| Sucres d’orge géants (au sol) | `/noel add 37` | -18912 |
| Boîte aux lettres du Père Noël (au sol) | `/noel add 38` | -18913 |
| Famille de pingouins (au sol) | `/noel add 39` | -18914 |
| Petit train de Noël (au sol) | `/noel add 40` | -18915 |
| Lutin et ses cadeaux (au sol) | `/noel add 41` | -18916 |
| Boule à neige géante (au sol) | `/noel add 42` | -18917 |
| Réverbère de Noël (au sol) | `/noel add 43` | -18918 |
| Lettres lumineuses NOËL (au sol) | `/noel add 44` | -18919 |

Les IDs -18530 à -18673, -18700 à -18723, -18800 à -18847, -18930 à -18949 et -19000 à -19155 sont réservés aux lueurs et aux groupes de LED. `/noel etat` indique si l’animation tourne. Les lumières ne sont visibles que de 20 h à 6 h, selon l’heure de chaque joueur (`/nuit` et `/jour`).

Tu peux aussi utiliser le nom, par exemple `/noel add aurore`. Déplace l’objet et valide avec la disquette. Utilise `/noel edit`, `/noel del`, `/noel list`, `/noel anim` (animation ou LED fixes) et `/noel cancel`. Conserve `scriptfiles/noel.db` lors des mises à jour.

Les modèles sont globaux. Aucun emplacement n’est imposé au premier démarrage. Teste un placement et sa persistance après redémarrage avant d’équiper toute la carte.
