"""Configurer Balade et le pack dans le dossier du serveur open.mp, serveur arrêté."""
import argparse
import json
import os
from pathlib import Path
import tempfile

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--garder-gamemode", action="store_true", help="Conserver le gamemode actuel")
args = parser.parse_args()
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
plugins = pawn.setdefault("legacy_plugins", [])
if not isinstance(plugins, list):
    raise SystemExit("Le paramètre pawn.legacy_plugins doit être une liste.")
models = root / art.get("models_path", "models")
names = "comete flocon sapin couronne aurore cascade zenith duo astrale polaire royale boreale filante voute30 marche voute10 voute20 chalet vinchaud bijoux crepes bougies jouets fromages".split()
sol = "bonhomme perenoel traineau renne grandsapin sapinled cadeaux cadeauled bouleled renneled etoileled cassenoisette sucres boitelettres pingouins train lutin bouleneige reverbere lettresnoel".split()
files = [models / (name + end) for name in names for end in (".dff", "_g.dff")]
files += [models / f"{name}_{g}.dff" for name in names for g in range(8 if name in ("aurore", "astrale", "polaire", "royale", "boreale", "filante", "voute30", "marche", "voute10", "voute20", "chalet", "vinchaud", "bijoux", "crepes", "bougies", "jouets", "fromages") else 7)]
files += [models / "noel.txd", models / "chalet.txd", models / "decos.txd", *(models / f"{name}{end}.dff" for name in sol for end in ("", "_g", "_0", "_1", "_2", "_3")), *(models / f"{name}_d.dff" for name in names[17:]), root / "filterscripts/noel.amx"]
lspd = "ext fen cour vitres park n0 n1 n2 n3 m0a m0b m1a m1b m2a m2b m3a m3b cabine palier porte portev grille p1 p2 p3 p4 p5 toit sas lueur parvis cabine2 portail toit2 parvis2 reflet0 reflet1 reflet2 reflet3 cache0 cache1 cache2 cache3".split()
files += [*(models / f"lspd_{name}.dff" for name in lspd), models / "lspd.txd", root / "filterscripts/lspd.amx"]
files += [root / "filterscripts/noelmap.amx", root / "plugins/streamer.dll", root / "plugins/streamer.so"]
if not args.garder_gamemode:
    files.append(root / "gamemodes/balade.amx")
    pawn["main_scripts"] = ["balade 1"]
for path in files:
    if not path.is_file() or not path.stat().st_size:
        raise SystemExit(f"Fichier absent ou vide : {path}")
art["enable"] = True
art.setdefault("models_path", "models")
# noelmap a besoin du plugin streamer. Un plugin déjà déclaré est conservé.
if not any(Path(item.strip().replace(chr(92), "/")).stem.lower() == "streamer" for item in plugins):
    plugins.append("streamer")
def script_name(value):
    name = value.strip().replace(chr(92), "/").lower()
    if name.startswith("./"):
        name = name[2:]
    return name[:-4] if name.endswith(".amx") else name

main = pawn.get("main_scripts", [])
uses_balade = bool(main) and all(
    script_name(item.split()[0]) in ("balade", "gamemodes/balade")
    for item in main if item.strip()
)
# Balade charge Noel, LSPD et NoelMap. Avec un autre gamemode, open.mp doit les charger.
pack = {"filterscripts/noel", "noel", "filterscripts/noelmap", "noelmap", "filterscripts/lspd", "lspd", "filterscripts/lspd_open", "lspd_open"}
side[:] = [item for item in side if script_name(item) not in pack]
if not uses_balade:
    side += ["filterscripts/noel", "filterscripts/lspd", "filterscripts/noelmap"]
(root / "scriptfiles").mkdir(exist_ok=True)
if settings == json.loads(before.decode("utf-8-sig")):
    print("Le pack est déjà configuré.")
    raise SystemExit(0)
backup = root / "config.json.avant-balade"
index = 0
while backup.exists():
    index += 1
    backup = root / f"config.json.avant-balade.{index}"
with backup.open("xb") as f:
    f.write(before)
with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=root, prefix="config.json.", delete=False) as f:
    json.dump(settings, f, ensure_ascii=False, indent=4)
    f.write("\n")
if config.read_bytes() != before:
    raise SystemExit("La configuration a changé pendant la préparation. Aucun remplacement effectué.")
os.replace(f.name, config)
print(f"Configuration active : {pawn.get('main_scripts', [])}. Sauvegarde : {backup.name}")

