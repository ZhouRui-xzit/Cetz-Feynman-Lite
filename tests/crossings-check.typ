#import "../lib.typ": diagram-data, feynman, render
#import "../src/strokes.typ": stroke-points
#import "../src/crossings.typ": crossing-parts, lengths, split-points
#import "../src/paths.typ": distance
#import "../examples/data/qed-cases.typ": cases
#let case = cases.at(8)
#let data = diagram-data(edges: case.edges, incoming: case.incoming, outgoing: case.outgoing)
#let samples(data) = {
  let result = (:)
  for r in data.routes { result.insert(r.id, stroke-points(r)) }
  result
}
#let full = samples(data)
#let off = crossing-parts(data, full)
#for r in data.routes { assert(off.at(r.id) == (full.at(r.id),)) }
#let parts = crossing-parts(data, full, gap: 0.12)
#assert(parts.g1.len() == 2)
#assert(parts.g2 == (full.g2,))
#assert(parts.g1.first().first() == full.g1.first() and parts.g1.last().last() == full.g1.last())
#let removed = lengths(full.g1).last() - parts.g1.fold(0, (sum, p) => sum+lengths(p).last())
#assert(calc.abs(removed - 0.24) < 0.00001)
// All interior samples retain their original positions/phase.
#for p in parts.g1 { assert(p.slice(1, p.len()-1).all(v => full.g1.contains(v))) }
#let shuffled = (..data, routes: data.routes.rev())
#assert(crossing-parts(shuffled, full, gap: 0.12) == parts)
// Merging overlapping cuts must not reconnect the hidden portion.
#let split = split-points(((0, 0), (1, 0), (2, 0), (3, 0)), ((0.8, 1.2), (1.1, 1.5)))
#assert(split == (((0, 0), (0.8, 0)), ((1.5, 0), (2, 0), (3, 0))))
// Real shared vertices and ordinary parallel waves must stay connected.
#let joined = diagram-data(("i", "v", (particle: "photon")), ("v", "o", (particle: "photon")), incoming: ("i",), outgoing: ("o",))
#let joined-samples = samples(joined)
#assert(crossing-parts(joined, joined-samples, gap: 0.12) == crossing-parts(joined, joined-samples))
#let parallel = diagram-data(("a", "b", (particle: "photon")), ("a", "b", (particle: "photon")))
#assert(crossing-parts(parallel, samples(parallel), gap: 0.12) == crossing-parts(parallel, samples(parallel)))
Crossing gaps: opt-in, phase preservation, stable IDs and vertex joins passed.
