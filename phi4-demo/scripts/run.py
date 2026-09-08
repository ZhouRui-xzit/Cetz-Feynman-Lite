"""Optional verification driver. Layout and rendering themselves use only Typst."""
from pathlib import Path
import time
import typst
ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / 'output'
OUTPUT.mkdir(exist_ok=True)
start = time.perf_counter()
typst.compile(str(ROOT / 'tests/check.typ'), root=str(ROOT))
print('PASS positive assertions: topology, endpoints, separation, determinism')
base = '#import "src/layout.typ": layout\n#import "src/examples.typ": contact, bubble, vertex, edge\n'
cases = [
 ('degree', 'let g = contact; g.edges.pop(); layout(g.vertices, g.edges)', 'invalid phi4 degree'),
 ('vertex ID', 'let g = contact; g.vertices.push(g.vertices.first()); layout(g.vertices, g.edges)', 'duplicate vertex ID'),
 ('edge ID', 'let g = contact; g.edges.push(g.edges.first()); layout(g.vertices, g.edges)', 'duplicate edge ID'),
 ('endpoint', 'let g = contact; g.edges.at(0).from = "missing"; layout(g.vertices, g.edges)', 'unknown endpoint'),
 ('style', 'let g = contact; g.edges.at(0).style = "photon"; layout(g.vertices, g.edges)', 'unknown edge style'),
 ('scope', 'let g = contact; g.vertices.push(vertex("x")); g.vertices.push(vertex("y")); layout(g.vertices, g.edges)', 'one or two interaction'),
 ('role', 'let g = contact; g.vertices.at(0).role = "unknown"; layout(g.vertices, g.edges)', 'unknown vertex role'),
 ('attachments', 'let g = bubble; g.vertices.at(2).role = "outgoing"; layout(g.vertices, g.edges)', 'incoming legs on left'),
 ('bend', 'let g = bubble; g.edges.at(0).bend = 2; layout(g.vertices, g.edges)', 'bend must be'),
 ('loop size', 'let g = contact; g.edges.at(0).insert("loop-size", 0); layout(g.vertices, g.edges)', 'loop-size must be'),
 ('loop on normal edge', 'let g = contact; g.edges.at(0).insert("loop-aspect", 2); layout(g.vertices, g.edges)', 'loop parameters require'),
]
for name, code, expected in cases:
    try:
        typst.compile((base + '#{ ' + code + ' }').encode(), root=str(ROOT))
    except Exception as exc:
        if expected not in str(exc):
            raise AssertionError(f'{name}: unexpected error: {exc}') from exc
        print('PASS rejects ' + name)
    else:
        raise AssertionError(name + ' was accepted')
typst.compile(str(ROOT / 'src/demo.typ'), output=str(OUTPUT / 'demo.pdf'), root=str(ROOT))
pages = typst.compile(str(ROOT / 'src/demo.typ'), format='png', ppi=130, root=str(ROOT))
if isinstance(pages, bytes):
    pages = [pages]
for index, page in enumerate(pages, 1):
    (OUTPUT / f'demo-{index}.png').write_bytes(page)
(OUTPUT / 'demo.png').write_bytes(pages[0])
print(f'PASS PDF and PNG compilation; elapsed {time.perf_counter() - start:.2f}s')
print('Python typst binding:', typst.__version__)
