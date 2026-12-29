"""Count intersecting pairs of nonincident centerlines in the multiloop gallery."""
from itertools import combinations
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]


def area(a, b, c):
    return (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])


def intersects(a, b, c, d):
    # Reject disjoint bounds before testing which side of each line the ends lie on.
    for i in (0, 1):
        if (max(a[i], b[i]) < min(c[i], d[i]) - 1e-9 or
                max(c[i], d[i]) < min(a[i], b[i]) - 1e-9):
            return False
    return (area(a, b, c) * area(a, b, d) <= 1e-12 and
            area(c, d, a) * area(c, d, b) <= 1e-12)


def count_pairs(graph):
    count = 0
    for first, second in combinations(graph["routes"], 2):
        if len({first["a"], first["b"], second["a"], second["b"]}) < 4:
            continue
        p, q = first["points"], second["points"]
        if any(intersects(a, b, c, d) for a, b in zip(p, p[1:]) for c, d in zip(q, q[1:])):
            count += 1
    return count


def main():
    data = json.loads(subprocess.check_output([
        "typst", "eval", "--root", ".", "--in", "tests/layout-metrics.typ",
        "--format", "json", "query(metadata).map(it => it.value)",
    ], cwd=ROOT))
    if not data or len(data) % 2:
        raise ValueError("Expected a pair of layouts for each case")
    print("Case     Basic   Inferred   Changed")
    before = after = changed = 0
    for basic, inferred in zip(data[::2], data[1::2]):
        if basic["case"] != inferred["case"] or basic["infer"] or not inferred["infer"]:
            raise ValueError("Mismatched case or layout mode")
        a, b = count_pairs(basic), count_pairs(inferred)
        diff = any(basic[k] != inferred[k] for k in ("positions", "routes"))
        before += a
        after += b
        changed += diff
        print(f"{basic['case']:<6} {a:7} {b:10}   {'yes' if diff else 'no'}")
    print(f"Total  {before:7} {after:10}   {changed}/{len(data) // 2}")


if __name__ == "__main__":
    main()
