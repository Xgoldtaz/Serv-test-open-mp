"""Configurer le pack dans le dossier du serveur open.mp, serveur arrêté."""
import json
import os
from pathlib import Path
import tempfile

root = Path(__file__).resolve().parent
config = root / "config.json"
if not config.is_file():
    raise SystemExit("Place le pack à la racine du serveur, à côté du config.json généré par open.mp.")
before = config.read_bytes()
settings = json.loads(before.decode("utf-8-sig"))
art = settings.setdefault("artwork", {})
pawn = settings.setdefault("pawn", {})
side = pawn.setdefault("side_scripts", [])
if not isinstance(side, list):
    raise SystemExit("Le paramètre pawn.side_scripts doit être une liste.")
models = root / art.get("models_path", "models")
names = "comete flocon sapin couronne aurore cascade zenith duo".split()
files = [models / (name + ".dff") for name in names]
files += [models / "noel.txd", root / "filterscripts/noel.amx"]
for path in files:
    if not path.is_file() or not path.stat().st_size:
        raise SystemExit(f"Fichier absent ou vide : {path}")
art["enable"] = True
art.setdefault("models_path", "models")
if not any(s.replace(chr(92), "/").lower() in ("filterscripts/noel", "filterscripts/noel.amx", "noel", "noel.amx") for s in side):
    side.append("filterscripts/noel")
(root / "scriptfiles").mkdir(exist_ok=True)
if settings == json.loads(before.decode("utf-8-sig")):
    print("Le pack est déjà configuré.")
    raise SystemExit(0)
backup = root / "config.json.avant-noel"
with backup.open("xb") as f:
    f.write(before)
with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=root, prefix="config.json.", delete=False) as f:
    json.dump(settings, f, ensure_ascii=False, indent=4)
    f.write("\n")
if config.read_bytes() != before:
    raise SystemExit("La configuration a changé pendant la préparation. Aucun remplacement effectué.")
os.replace(f.name, config)
print("Modèles activés et filterscript ajouté. Sauvegarde locale dans config.json.avant-noel.")

