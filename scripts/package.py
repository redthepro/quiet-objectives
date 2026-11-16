"""Build an installable archive; verify its top-level folder and TOC entries."""
from pathlib import Path
import re
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
name = "remove-quest-log-4-restedxp"
addon = root / name
toc = (addon / f"{name}.toc").read_text(encoding="utf-8")
version = re.search(r"^## Version: (.+)$", toc, re.MULTILINE).group(1).strip()
output = root / "dist" / f"{name}-{version}.zip"
output.parent.mkdir(exist_ok=True)
entries = [line.strip() for line in toc.splitlines() if line.strip() and not line.startswith("#")]
for entry in entries:
    assert (addon / entry).is_file(), f"Missing TOC file: {entry}"
with ZipFile(output, "w", ZIP_DEFLATED) as archive:
    for path in sorted(addon.iterdir()):
        if path.is_file():
            archive.write(path, f"{name}/{path.name}")
    archive.write(root / "LICENSE", f"{name}/LICENSE")
with ZipFile(output) as archive:
    assert archive.testzip() is None
    assert set(archive.namelist()) == {f"{name}/{name}.toc", f"{name}/RemoveQuestLog.lua", f"{name}/LICENSE"}
print(output)
