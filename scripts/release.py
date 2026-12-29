"""Build and validate a Universe submission without changing Git or publishing."""
from pathlib import Path
import hashlib
import json
import re
import shutil
import subprocess
import tempfile
import tomllib

ROOT = Path(__file__).resolve().parents[1]
META = tomllib.loads((ROOT / "typst.toml").read_text(encoding="utf-8"))["package"]
NAME, VERSION = META["name"], META["version"]
assert re.fullmatch(r"[a-z][a-z0-9-]*", NAME)
assert re.fullmatch(r"\d+\.\d+\.\d+", VERSION)

def compile_typst(source, dest, root, package_path=None):
    args = ["typst", "compile", str(source), str(dest), "--root", str(root)]
    if package_path:
        args += ["--package-path", str(package_path)]
    subprocess.run(args, check=True)

def main():
    # A fresh, uniquely named build never deletes or overwrites another release.
    output = ROOT / "output"
    output.mkdir(exist_ok=True)
    build = Path(tempfile.mkdtemp(prefix="release-", dir=output))
    package = build / "packages" / "preview" / NAME / VERSION
    package.mkdir(parents=True)
    for filename in ("typst.toml", "lib.typ", "LICENSE", "README.md", "CHANGELOG.md"):
        shutil.copy2(ROOT / filename, package / filename)
    # Only documentation from the checkout's exclusion list is submitted.
    manifest = package / "typst.toml"
    manifest.write_text(re.sub(r"^exclude = .*", 'exclude = ["/docs/**"]',
                               manifest.read_text(encoding="utf-8"), flags=re.M), encoding="utf-8")
    assert tomllib.loads(manifest.read_text(encoding="utf-8"))["package"]["exclude"] == ["/docs/**"]
    shutil.copytree(ROOT / "src", package / "src")
    # Documentation is submitted for Universe links but excluded from downloads.
    (package / "docs").mkdir()
    for filename in ("quickstart.typ", "api-reference.typ"):
        shutil.copy2(ROOT / "docs" / filename, package / "docs" / filename)
    shutil.copytree(ROOT / "docs/snippets", package / "docs/snippets")
    shutil.copytree(ROOT / "docs/readme-examples", package / "docs/readme-examples")
    snippets = list((package / "docs" / "snippets").glob("*.typ"))
    for snippet in snippets:
        text = snippet.read_text(encoding="utf-8")
        snippet.write_text(text.replace('"../../lib.typ"', f'"@preview/{NAME}:{VERSION}"'), encoding="utf-8")
    manual = package / "docs/quickstart.typ"
    manual_text = manual.read_text(encoding="utf-8")
    manual_text = manual_text.replace(
        'Examples use a local checkout. Import paths are relative to #raw("docs/snippets/");\n'
        'when copying an example to the repository root, change #raw("../../lib.typ") to #raw("lib.typ").',
        f'Examples import #raw("@preview/{NAME}:{VERSION}"). Copy the imports and the '
        'canvas into your document to run an example.')
    manual.write_text(manual_text, encoding="utf-8")
    compile_typst(package / "docs/quickstart.typ", package / "docs/manual.pdf", package, build / "packages")
    readme_path = package / "README.md"
    readme_path.write_text(readme_path.read_text(encoding="utf-8").replace(
        "The release builder adds a compiled PDF manual to this list in the submission copy.",
        "- [PDF user guide and API reference](docs/manual.pdf)."), encoding="utf-8")
    # A second installation contains runtime files only: docs cannot mask missing imports.
    runtime = build / "runtime" / "preview" / NAME / VERSION
    runtime.mkdir(parents=True)
    for filename in ("typst.toml", "lib.typ", "LICENSE", "README.md", "CHANGELOG.md"):
        shutil.copy2(package / filename, runtime / filename)
    shutil.copytree(package / "src", runtime / "src")
    consumer = build / "consumer"
    consumer.mkdir()
    readme = (package / "README.md").read_text(encoding="utf-8")
    for i, block in enumerate(re.findall(r"```typst\n(.*?)```", readme, re.S)):
        assert f'"@preview/{NAME}:{VERSION}"' in block, f"Stale package import in README example {i + 1}"
        source = consumer / f"readme-{i}.typ"
        source.write_text(block, encoding="utf-8")
        compile_typst(source, source.with_suffix(".pdf"), consumer, build / "runtime")
        names = ("self-energy", "gluon-loop", "custom-vertex", "compton-s", "compton-u")
        example = package / "docs/readme-examples" / (names[i] + ".typ")
        assert example.read_text(encoding="utf-8").strip() == block.strip(), "Run scripts/readme_examples.py first"
    for snippet in snippets:
        source = consumer / snippet.name
        shutil.copy2(snippet, source)
        compile_typst(source, source.with_suffix(".pdf"), consumer, build / "runtime")
    for link in re.findall(r"\]\(([^)]+)\)", readme):
        if "://" not in link and not link.startswith("#"):
            assert (package / link.split("#")[0]).exists(), f"Broken README link: {link}"
    files = sorted(p for p in package.rglob("*") if p.is_file())
    assert all(not {"output", "phi4-demo", ".git", "tikz-feynman"}.intersection(p.relative_to(package).parts) for p in files)
    report = {"name": NAME, "version": VERSION, "submission": str(package),
              "runtime_bytes": sum(p.stat().st_size for p in runtime.rglob("*") if p.is_file()),
              "files": {p.relative_to(package).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest() for p in files}}
    (build / "manifest.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
    (output / "latest-release.txt").write_text(str(package), encoding="utf-8")
    print(f"PASS release: {package}")
    print(f"PASS runtime-only imports, README links and {len(snippets)} documentation examples")

if __name__ == "__main__":
    main()
