#import "layout.typ": layout
#import "render.typ": render
#import "examples.typ": cases
#set page(width: 180mm, height: 240mm, margin: 14mm)
#set text(font: "Noto Sans SC", size: 10pt)
#text(size: 22pt, weight: "bold")[Topology-first / $phi^4$]
#v(3mm)
Pure Typst layout · CeTZ rendering · No input coordinates
#v(7mm)
#grid(columns: (1fr, 1fr), column-gutter: 10mm, row-gutter: 9mm,
  ..cases.map(item => block[
    #text(weight: "bold")[#item.at(0)]
    #v(3mm)
    #align(center, render(layout(item.at(1).vertices, item.at(1).edges)))
    #v(2mm)
    #text(size: 8pt)[#layout(item.at(1).vertices, item.at(1).edges).loops loop(s)]
  ])
)
#v(8mm)
#text(size: 13pt, weight: "bold")[Dashed routing checks]
#v(5mm)
#grid(columns: (1fr, 1fr), column-gutter: 10mm, row-gutter: 7mm,
  ..cases.map(item => {
    let g = item.at(1)
    let dashed = g.edges.map(e => { e.style = "dashed"; e })
    block[#align(center, render(layout(g.vertices, dashed)))]
  })
)
#v(7mm)
#text(size: 8pt, fill: rgb("555555"))[Demo scope: one or two interaction vertices. Momentum annotations and generic graph layout are deferred.]

#pagebreak()
#text(size: 22pt, weight: "bold")[Geometry controls]
#v(7mm)
#import "examples.typ": sunset, tadpole, edge
#grid(columns: (1fr, 1fr), column-gutter: 10mm, row-gutter: 10mm,
  ..(0.35, 0.65, 1).map(bend => {
    let g = sunset
    g.edges = g.edges.map(e => {
      if e.id == "p1" { e.bend = bend }
      if e.id == "p3" { e.bend = -bend }
      e
    })
    block[Sunset: bend = ±#bend #v(4mm) #align(center, render(layout(g.vertices, g.edges)))]
  }),
  ..((1, 90deg), (0.6, 90deg), (0.6, 65deg)).map(config => {
    let g = tadpole
    g.edges.at(2) = edge("p", "v", "v", loop-size: 0.8,
      loop-aspect: config.at(0), loop-angle: config.at(1), style: "dashed")
    block[Tadpole: aspect #config.at(0), angle #(config.at(1) / 1deg)°
      #v(4mm) #align(center, render(layout(g.vertices, g.edges)))]
  })
)
