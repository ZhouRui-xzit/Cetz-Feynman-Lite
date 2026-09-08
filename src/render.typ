#import "@preview/cetz:0.5.2"
#import "paths.typ": frame, offset-point, add, mul
#import "annotations.typ": momentum-data, arrow-data
#let arrowhead(tip, direction, stroke) = {
  import cetz.draw: line
  let normal = (-direction.at(1), direction.at(0))
  let back = add(tip, mul(direction, -0.13))
  line(add(back, mul(normal, 0.06)), tip, add(back, mul(normal, -0.06)), stroke: stroke)
}
#let draw-diagram(result) = {
  import cetz.draw: *
  for route in result.routes {
    let st = route.style
    let stroke = (paint: st.paint, thickness: st.thickness,
      dash: if st.line == "dashed" {"dashed"} else if st.line == "dotted" {"dotted"} else {"solid"})
    let length = route.table.length*(route.end - route.start)
    let cycles = calc.max(1, calc.round(length/st.wavelength))
    let steps = int(calc.max(64, cycles*24))
    let sample(offset-sign: 1) = range(steps+1).map(i => {
      let t = i/steps
      let s = route.start + t*(route.end - route.start)
      let f = frame(route.table, s)
      let taper = calc.min(1, t*12, (1-t)*12)
      if st.line == "double" {
        add(f.point, mul(f.normal, offset-sign*st.amplitude*taper))
      } else if st.line == "wave" {
        add(f.point, mul(f.normal, st.amplitude*calc.sin(t*cycles*360deg)*taper))
      } else if st.line == "coil" {
        let angle = t*cycles*360deg
        add(add(f.point, mul(f.normal, st.amplitude*calc.sin(angle)*taper)),
          mul(f.tangent, st.amplitude*1.5*(calc.cos(angle)-1)*taper))
      } else { f.point }
    })
    line(..sample(), stroke: stroke)
    if st.line == "double" { line(..sample(offset-sign: -1), stroke: stroke) }
    if route.arrow != "none" {
      let a = arrow-data(route)
      arrowhead(a.tip, a.direction, (paint: st.paint, thickness: st.thickness))
    }
  }
  for v in result.vertices {
    let p = result.positions.at(v.id)
    if ("dot", "circle", "blob").contains(v.marker) {
      circle(p, radius: v.size, fill: if v.marker == "circle" {none} else {v.fill}, stroke: if v.marker == "dot" {none} else {v.stroke})
    } else if v.marker == "cross" {
      line(add(p, (-v.size, -v.size)), add(p, (v.size, v.size)), stroke: v.stroke)
      line(add(p, (-v.size, v.size)), add(p, (v.size, -v.size)), stroke: v.stroke)
    }
    if v.label != none { content(add(p, v.label-offset), v.label) }
  }
  for route in result.routes {
    if route.label != none { content(offset-point(route.table, route.label-at, route.label-offset), route.label) }
    let m = momentum-data(route)
    if m != none {
      let stroke = (paint: route.style.paint, thickness: 0.7pt)
      line(..m.points, stroke: stroke)
      arrowhead(m.tip, m.direction, stroke)
      if m.label != none { content(m.label-position, m.label) }
    }
  }
}
#let render(result, unit: 9mm) = cetz.canvas(length: unit, draw-diagram(result))
