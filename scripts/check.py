"""Compile the regression suite and render previews with the Typst CLI."""
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "output"
COMPILE = ["typst", "compile", "--root", "."]
PRELUDE = """#import "lib.typ": diagram-data, styles, register-style, render
#let vs = ((id:"a",at:(0,0)),(id:"b",at:(3,0)))
#let result = """


def compile_target(source, name, *options):
    subprocess.run([*COMPILE, source, OUT / name, *options], cwd=ROOT, check=True)
    print("PASS", name, flush=True)


def check_rejection(case):
    result = subprocess.run(
        [*COMPILE, "-", "-"], cwd=ROOT, input=(PRELUDE + case["code"]).encode(),
        stdout=subprocess.DEVNULL, stderr=subprocess.PIPE,
    )
    error = result.stderr.decode("utf-8", errors="replace")
    if not result.returncode or case["expected"] not in error:
        raise RuntimeError(f"Unexpected result for {case['name']}: {error}")
    print("PASS rejects", case["name"], flush=True)


def main():
    OUT.mkdir(exist_ok=True)
    tests = sorted(ROOT.glob("tests/*check.typ"))
    examples = sorted(ROOT.glob("examples/*.typ"))
    cases = json.loads((ROOT / "tests/invalid-cases.json").read_text(encoding="utf-8"))
    if not (tests and examples and cases):
        raise RuntimeError("Missing test documents, examples or invalid-input cases")
    for source in tests + examples:
        compile_target(source, source.stem + ".pdf")
    for case in cases:
        check_rejection(case)
    for source in examples:
        compile_target(source, source.stem + "-{p}.png", "--ppi", "140")
    compile_target("examples/photon-crossings.typ", "photon-crossings-transparent.png",
                   "--ppi", "140", "--input", "transparent=true")
    print(f"PASS {len(tests)} test documents, {len(cases)} invalid inputs, {len(examples)} examples")


if __name__ == "__main__":
    main()
