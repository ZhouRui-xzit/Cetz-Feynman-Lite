"""Build README images and copyable sources directly from its code blocks."""
from pathlib import Path
import re
import subprocess
import tempfile

root = Path(__file__).resolve().parents[1]
dest = root / "docs/readme-examples"
dest.mkdir(exist_ok=True)
blocks = re.findall(r"```typst\n(.*?)```", (root / "README.md").read_text(encoding="utf-8"), re.S)
names = ("self-energy", "gluon-loop", "custom-vertex", "compton-s", "compton-u")
assert len(blocks) == len(names)
(root / "output").mkdir(exist_ok=True)
with tempfile.TemporaryDirectory(dir=root / "output", prefix="readme-") as scratch:
    for name, source in zip(names, blocks):
        (dest / (name + ".typ")).write_text(source, encoding="utf-8")
        local = Path(scratch) / (name + ".typ")
        local.write_text(source.replace('"@preview/cetz-feynman-lite:0.1.0"', '"../../lib.typ"'), encoding="utf-8")
        subprocess.run(["typst", "compile", str(local), str(dest / (name + ".svg")),
                        "--root", str(root), "--format", "svg"], check=True)
        print("PASS README example:", name)

# Both previews use exactly the same topology from the multiloop gallery.
for name, infer in (("ladder-basic", "false"), ("ladder-inferred", "true")):
    subprocess.run(["typst", "compile", "--root", str(root), "--input", "case=G6",
                    "--input", f"infer={infer}", str(root / "examples/multiloop-auto.typ"),
                    str(dest / f"{name}.svg")], check=True)
    print("PASS README comparison:", name)
