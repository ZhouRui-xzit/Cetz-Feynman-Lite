// typst compile --root . examples/momentum-loops.typ output/momentum-loops.pdf
#import "../lib.typ": diagram-data, render
#import "data/multiloop.typ": cases
#import "data/momentum-loops.typ": with-momenta, momentum-unit

#set page(paper: "a4", margin: (x: 16mm, y: 15mm))
#let ink = rgb("#182f43")
#let muted = rgb("#415e72")
#let teal = rgb("#006d70")
#let rule = rgb("#bfd1d8")
#set text(font: "Libertinus Serif", size: 10pt, fill: ink)
#let topics = (
  [Electron self-energy], [Photon and electron self-energies],
  [Quark and ghost contributions], [Gluon self-energy],
  [Scalar self-energy and vacuum graphs], [Yukawa and QED scattering],
)
#let sheet(n) = {
  grid(columns: (1fr, auto),
    text(size: 9pt, weight: "bold", tracking: 0.8pt, fill: teal)[CeTZ FEYNMAN LITE],
    text(fill: muted)[Loop momenta #h(4mm) #(n+1) / 6])
  v(1mm)
  line(length: 100%, stroke: 0.8pt + teal)
  v(1mm)
  text(size: 21pt, weight: "bold", topics.at(n))
  parbreak()
  text(fill: muted)[Each thin arrow defines an independent loop momentum. Arrows on propagators denote particle flow.]
  v(2mm)
  for c in cases.slice(3*n, 3*n+3) {
    block(width:100%, above: 3mm, below: 0pt, breakable: false)[
      #line(length: 100%, stroke: 0.5pt + rule)
      #v(0.6mm)
      #grid(columns: (auto, 1fr, auto), gutter: 3mm,
        text(weight: "bold", fill: teal, c.id),
        text(size: 11pt, weight: "bold", c.title),
        text(fill: muted)[#c.loops loops])
      #block(width: 100%, height: 58mm, above: 0pt, below: 0pt, align(center+horizon,
        render(diagram-data(..with-momenta(c)), unit: momentum-unit(c), crossing-gap: c.gap)))
    ]
  }
  v(2mm)
  line(length: 100%, stroke: 0.5pt + rule)
  text(size: 9pt, fill: muted)[Removing the marked propagators leaves a spanning tree. Label spacing follows the measured math bounds. Diagrams use individual scales.]
}
#for n in range(6) {
  if n > 0 {pagebreak()}
  sheet(n)
}
