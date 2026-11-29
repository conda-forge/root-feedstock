"""Remove the parts of the openui5 runtime that ROOT's web GUIs do not use.

ROOT 6.42 installs the complete openui5 runtime (~400 MB). Up to 6.40 it shipped
a trimmed copy with only the libraries its web GUIs use, five themes, and
English texts; trim the runtime the same way.

Usage: python prune_openui5.py <ui5 distribution directory>
"""

import json
import shutil
import sys
from pathlib import Path

# Libraries used by ROOT's ui5/ and JSROOT code; their dependencies are kept too
KEEP_LIBRARIES = {
    "sap.m",
    "sap.tnt",
    "sap.ui.codeeditor",
    "sap.ui.commons",
    "sap.ui.core",
    "sap.ui.layout",
    "sap.ui.table",
    "sap.ui.unified",
    "sap.uxap",
}
KEEP_THEMES = {"base", "sap_fiori_3", "sap_fiori_3_dark", "sap_horizon", "sap_horizon_dark"}


def main(distribution: Path) -> None:
    resources = distribution / "resources"
    libraries = {}
    for manifest in resources.rglob("manifest.json"):
        data = json.loads(manifest.read_text(encoding="utf-8"))
        app = data.get("sap.app", {})
        if app.get("type") != "library":
            continue
        # Lazy dependencies are kept as well, they may be loaded at runtime
        deps = data.get("sap.ui5", {}).get("dependencies", {}).get("libs", {})
        libraries[app["id"]] = (manifest.parent, list(deps))

    keep, todo = set(), list(KEEP_LIBRARIES)
    while todo:
        name = todo.pop()
        if name in keep:
            continue
        if name not in libraries:
            raise SystemExit(f"openui5 library {name} is required but missing")
        keep.add(name)
        todo.extend(libraries[name][1])

    keep_dirs = [libraries[name][0] for name in keep]
    # Remove whole libraries that are not needed, unless a kept library lives inside
    for name, (path, _) in libraries.items():
        if name in keep or any(k.is_relative_to(path) for k in keep_dirs):
            continue
        shutil.rmtree(path, ignore_errors=True)

    for path in sorted(resources.rglob("*"), reverse=True):
        if not path.exists():
            continue
        rel = path.relative_to(resources).as_posix()
        if path.is_dir():
            if path.parent.name == "themes" and path.name not in KEEP_THEMES:
                shutil.rmtree(path)
            continue
        name = path.name
        if (
            "-dbg." in name
            or name.endswith(".map")
            or (name.startswith("messagebundle_") and not name.startswith("messagebundle_en"))
            or ("/cldr/" in f"/{rel}" and name != "en.json")
        ):
            path.unlink()

    for path in sorted(resources.rglob("*"), reverse=True):
        if path.is_dir() and not any(path.iterdir()):
            path.rmdir()

    print(f"Kept openui5 libraries: {', '.join(sorted(keep))}")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
