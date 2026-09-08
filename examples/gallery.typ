#import "@preview/cetz:0.5.2"
#import "../lib.typ": diagram-data, render, styles, register-style
#set page(width: 190mm, height: auto, margin: 12mm)
#set text(size: 10pt)
#let base = ((id: "z", at: (0, 0), marker: "none"), (id: "a", at: (4, 0), marker: "none"))
#let line-demo(particle, ..options) = render(diagram-data(vertices: base,
  edges: ((from: "z", to: "a", particle: particle, ..options.named()),)), unit: 10mm)
= Propagator registry
#for particle in ("scalar", "fermion", "photon", "gluon", "ghost", "double") [
  #block[#particle #h(5mm) #line-demo(particle, momentum: (label: $p$,))]
]
#let custom = register-style(styles, "heavy", (line: "double", arrow: "backward", paint: blue, thickness: 1.2pt))
Custom preset + per-edge override:
#render(diagram-data(vertices: base, registry: custom, edges: (
  (from: "z", to: "a", particle: "heavy", style: (paint: red)),
)))
#pagebreak()
= Vertex symbols
#for marker in ("none", "dot", "cross", "circle", "blob") [
  #block[#marker #h(5mm) #render(diagram-data(
    vertices: ((id: "i", at: (-1.5, 0), marker: "none"),
      (id: "v", at: (0, 0), marker: marker, size: 0.25, fill: if marker == "blob" {luma(85%)} else {black}, label: $V$, label-offset: (0, 0.6)),
      (id: "o", at: (1.5, 0), marker: "none")),
    edges: (("i", "v", (particle: "fermion")), ("v", "o", (particle: "photon"))),
  ))]
]
#pagebreak()
= Curves and independent momentum
Forward particle flow; backward momentum on the left:
#line-demo("fermion", bend: 0.6, momentum: (label: $p+k$, direction: "backward", offset: 0.35))

Backward particle flow; forward momentum on the right:
#line-demo("fermion", arrow: "backward", momentum: (label: $q$, side: "right"))

Parallel edges (stable IDs), independent labels:
#render(diagram-data(vertices: base, edges: (
  (id: "upper", from: "z", to: "a", particle: "photon", bend: 0.3, momentum: (label: $k$,)),
  (id: "lower", from: "z", to: "a", particle: "fermion", bend: -0.3, momentum: (label: $p$, side: "right")),
)))

Self-loop with momentum:
#render(diagram-data(vertices: ((id: "v", at: (0, 0)),), edges: (
  (from: "v", to: "v", particle: "fermion", loop-size: 0.85, momentum: (label: $ell$, side: "right")),
)))

Cubic with wave and edge label:
#line-demo("photon", controls: ((1, 1.2), (3, -1.2)), label: $gamma$, label-at: 0.25,
  momentum: (label: $k$, at: 0.7, span: 0.25, side: "right"))
#pagebreak()
= Curved style coverage
#for particle in ("scalar", "fermion", "photon", "gluon", "ghost", "double") [
  #block[#particle]
  #grid(columns: (1fr, 1fr, 1fr), gutter: 8mm,
    line-demo(particle, bend: 0.5),
    line-demo(particle, controls: ((1, 1), (3, -1))),
    render(diagram-data(vertices: ((id: "v", at: (0, 0)),), edges: (
      (from: "v", to: "v", particle: particle, loop-size: 0.55, loop-aspect: 0.75),
    ))),
  )
]
