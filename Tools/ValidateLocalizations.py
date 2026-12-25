"""Validate catalog coverage and formatting without third-party dependencies."""
import json
from pathlib import Path
import re

root = Path(__file__).resolve().parent.parent
catalog = json.loads((root / "Resources/Localizations.json").read_text())
assert set(catalog) == {"en", "zh-Hans", "zh-Hant", "ja", "ko", "es", "pt-BR"}
english = catalog["en"]
for language, strings in catalog.items():
    assert strings.keys() == english.keys(), language
    for key, value in strings.items():
        assert value.strip(), (language, key)
        assert re.findall(r"%[0-9]*[dX@]", key) == re.findall(r"%[0-9]*[dX@]", value), (language, key)
for file in (root / "Sources").glob("*.swift"):
    source = file.read_text()
    keys = re.findall(r'\bL\("([^"]+)"\)', source)
    if file.name == "App.swift":
        keys += re.findall(r'\balert\("([^"]+)"', source)
        keys += re.findall(r'\("([^"]+)","(?:undo|redo|cut|copy|paste|selectAll):"', source)
    for key in keys:
        assert key in english, (file.name, key)
print(f"PASS — {len(english)} localization keys in {len(catalog)} languages, source coverage, format placeholders.")
