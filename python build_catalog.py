import json
from pathlib import Path

MODELS_DIR = Path("models")
THUMBS_DIR = Path("thumbs")
CATALOG_FILE = Path("catalog.json")

MODELS_DIR.mkdir(exist_ok=True)
THUMBS_DIR.mkdir(exist_ok=True)

# Preserve existing per-handle calibrations (rot, lengthMm, depthMm, finish)
existing = {}
if CATALOG_FILE.exists():
    try:
        for item in json.loads(CATALOG_FILE.read_text(encoding="utf-8")):
            existing[item["id"]] = item
    except Exception:
        pass

catalog = []
for glb in sorted(MODELS_DIR.glob("*.glb")):
    slug = glb.stem
    prev = existing.get(slug, {})
    thumb_url = f"./thumbs/{slug}.jpg" if (THUMBS_DIR / f"{slug}.jpg").exists() else ""

    catalog.append({
        "id": slug,
        "name": prev.get("name", slug.replace("-", " ").replace("_", " ").upper()),
        "url": f"./models/{glb.name}",
        "thumb": thumb_url,
        "lengthMm": prev.get("lengthMm", 224),
        "depthMm": prev.get("depthMm", 0),
        "rot": prev.get("rot", [0, 0, 0]),
        "finish": prev.get("finish", "original")
    })

CATALOG_FILE.write_text(json.dumps(catalog, indent=2), encoding="utf-8")
print(f"Updated catalog.json with {len(catalog)} handle(s).")