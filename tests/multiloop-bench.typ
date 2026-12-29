// One unpinned graph per page. Use the same fixtures when timing older checkouts.
#import "/lib.typ": diagram-data, render
#import "/examples/data/multiloop.typ": cases, topology
#set page(width: auto, height: auto, margin: 5mm)
#let options = if sys.inputs.at("infer", default: "true") == "false" {(infer: false)} else {(:)}
#for (i, c) in cases.enumerate() {
  if i > 0 { pagebreak() }
  [#c.id #h(4mm)]
  render(diagram-data(..topology(c), layout: options), unit: c.unit, crossing-gap: c.gap)
}
