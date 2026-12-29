// typst compile --root . examples/multiloop-auto.typ output/multiloop-auto.pdf
// Add --input case=G6 to render a single automatic diagram.
#import "../lib.typ": diagram-data, render
#import "data/multiloop.typ": cases, topology

#let ink = rgb("#152f43")
#let muted = rgb("#456074")
#let teal = rgb("#006b6b")
#let rule = rgb("#bed1d8")
#set text(font: "Libertinus Serif", size: 10pt, fill: ink)
#set page(paper: "a4", margin: (x: 16mm, y: 15mm))
#let small(label) = text(size: 9.5pt, fill: muted, label)
#let notes = (
  E1: [The inner photon sits above the straight fermion segment with the same endpoints.],
  E2: [The two photon lines cross once above the electron line.],
  E3: [The closed fermion loop sits above its two attachments on the electron line.],
  E4: [A single rung connects the upper and lower halves of a closed fermion loop.],
  E5: [Three pairwise crossings are separated. The outgoing leg stays outside the loop region.],
  E6: [Four nested photon lines follow the order of their endpoints along the electron line.],
  G1: [Opposite sides separate the gluon coils while preserving the order of the four quark vertices.],
  G2: [Three gluons connect the quark line to one off-axis vertex.],
  G3: [A gluon connects the two halves of a directed ghost loop.],
  G4: [The three parallel gluons keep their existing automatic routing.],
  G5: [Two vertical gluon rungs connect the upper and lower quark lines.],
  G6: [The three rungs are vertical. Both external gluons lie on the central axis.],
  S1: [The scalar sunset keeps its existing parallel-edge routing.],
  S2: [The four parallel scalar edges keep their original shapes.],
  S3: [The simple cycle with doubled edges keeps its circular layout.],
  Y1: [Three nested scalar exchanges follow a single fermion line.],
  B1: [Both open fermion lines are horizontal. The three photon exchanges are vertical.],
  B2: [Both fermion lines remain horizontal, with a single crossing between photons.],
)
#let draw(c, infer: true) = {
  let d = diagram-data(..topology(c), layout: (infer: infer))
  let unit = if infer or c.id in ("G4", "S1", "S2", "S3") { c.unit } else { 5.5mm }
  render(d, unit: unit, crossing-gap: c.gap)
}

#let sheet(index, group) = {
  let topic = ("Quantum electrodynamics", "Quantum chromodynamics", "Scalar fields", "Yukawa and QED scattering").at(
    if index < 2 {0} else if index < 4 {1} else {index - 2})
  grid(columns: (1fr, auto), text(fill: teal, weight: "bold", tracking: 0.8pt)[CeTZ FEYNMAN LITE],
    small[Automatic placement #h(4mm) #(index+1) / 6])
  v(1mm)
  line(length: 100%, stroke: 0.8pt + teal)
  v(1mm)
  text(size: 21pt, weight: "bold", topic)
  parbreak()
  small[Both columns use the same connections and external roles. No coordinates, main lines or routes are supplied.]
  v(3mm)
  grid(columns: (1fr, 1fr), gutter: 8mm,
    ..([Previous layout], [Automatic recognition]).map(t => block(
      width: 100%, inset: 2mm, fill: rgb("#ebf4f4"), align(center, text(fill: teal, weight: "bold", t)))))
  for c in group {
    block(width: 100%, above: 4mm, below: 0pt, breakable: false)[
      #line(length: 100%, stroke: 0.6pt + rule)
      #v(1mm)
      #grid(columns: (auto, 1fr, auto), gutter: 3mm,
        text(weight: "bold", fill: teal, c.id), text(size: 11pt, weight: "bold", c.title),
        small[#c.loops loops])
      #grid(columns: (1fr, 1fr), gutter: 8mm, ..(false, true).map(mode =>
        block(width: 100%, height: 45mm, above: 0pt, below: 0pt, align(center+horizon, draw(c, infer: mode)))))
      #small(notes.at(c.id))
    ]
  }
  v(4mm)
  line(length: 100%, stroke: 0.6pt + rule)
  small[Drawings are scaled to fit. Dots mark interaction vertices. The gap setting is identical in both columns.]
}
#if "case" in sys.inputs {
  set page(width: auto, height: auto, margin: 4mm)
  let c = cases.find(c => c.id == sys.inputs.case)
  assert(c != none, message: "Unknown multiloop case")
  draw(c, infer: sys.inputs.at("infer", default: "true") != "false")
} else {
  for i in range(6) {
    if i > 0 {pagebreak()}
    sheet(i, cases.slice(i*3, i*3+3))
  }
}
