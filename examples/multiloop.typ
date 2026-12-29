// typst compile --root . examples/multiloop.typ output/multiloop.pdf
// Add --input case=E5 for one figure, --input gap=0 to disable gaps.
#import "../lib.typ": diagram-data, render
#import "data/multiloop.typ": cases, qed, qcd, others

#let figure-for(c) = render(
  diagram-data(..c.args), unit: c.unit,
  crossing-gap: float(sys.inputs.at("gap", default: str(c.gap))),
)
#let ink = rgb("#182d42")
#let muted = rgb("#4a6272")
#let rule = rgb("#c9d6dc")
#set text(font: "Libertinus Serif", size: 10pt, fill: ink)
#set page(paper: "a4", margin: (x: 16mm, y: 15mm))

#let sheet(index, title, subtitle, group, accent, note) = {
  let small(body) = text(size: 9pt, fill: muted, body)
  grid(columns: (1fr, auto),
    text(size: 9pt, weight: "bold", tracking: 1pt, fill: accent)[CeTZ FEYNMAN LITE],
    small[Multiloop diagrams #h(4mm) #index / 3],
  )
  v(2mm)
  line(length: 100%, stroke: 0.8pt + accent)
  v(2mm)
  text(size: 24pt, weight: "bold", title)
  parbreak()
  text(size: 11pt, fill: muted, subtitle)
  v(5mm)
  grid(columns: (1fr, 1fr), column-gutter: 10mm, row-gutter: 3mm,
    ..group.map(c => block(width: 100%, height: 61mm, above: 0pt, below: 0pt)[
      #line(length: 100%, stroke: 0.5pt + rule)
      #v(1mm)
      #grid(columns: (auto, 1fr, auto), column-gutter: 2.3mm, align: horizon,
        text(fill: accent, weight: "bold", c.id),
        text(weight: "bold", size: 10.5pt, c.title),
        small[#c.loops loops],
      )
      #block(width: 100%, height: 40mm, above: 0pt, below: 0pt,
        align(center + horizon, figure-for(c)))
      #align(center, small(c.note))
    ]))
  v(2mm)
  line(length: 100%, stroke: 0.5pt + rule)
  v(1mm)
  small(note)
}

#if "case" in sys.inputs {
  set page(width: auto, height: auto, margin: 4mm)
  let c = cases.find(c => c.id == sys.inputs.case)
  assert(c != none, message: "Unknown multiloop case")
  figure-for(c)
} else {
  sheet(1, [Quantum electrodynamics],
    [Electron and photon self-energies from two to four loops.], qed, rgb("#146c78"),
    [A dot marks an interaction. At a crossing the interrupted wave passes under the continuous one.
    In E1 the thin arrows indicate independent loop momenta.])
  pagebreak()
  sheet(2, [Quantum chromodynamics],
    [Quark and gluon self-energies with three- and four-gluon vertices.], qcd, rgb("#a14128"),
    [Coils denote gluons. In G1 two gluons cross without interacting. In G2 three gluons meet at the upper dot.
    The dotted loop in G3 carries directed ghost lines.])
  pagebreak()
  sheet(3, [Scalar fields and scattering],
    [Vacuum diagrams, self-energies and four-point functions.], others, rgb("#635190"),
    [S2 and S3 use automatic layout. B1 and B2 have identical external ordering and differ by a photon exchange.
    The figures show selected topologies only.])
}
