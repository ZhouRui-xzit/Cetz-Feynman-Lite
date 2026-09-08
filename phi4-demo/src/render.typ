#import "@preview/cetz:0.5.2"
#import "geometry.typ": point, tangent, wave
#import "routing.typ": crossing-display, split-at-crossings, distance
#let draw-diagram(result) = {
  import cetz.draw: *
  let display = if result.at("crossings", default: ()).len() > 0 {crossing-display(result)} else {none}
  for (index, route) in result.routes.enumerate() {
    let s = (paint: black, thickness: 0.9pt,
      dash: if route.style == "dashed" {"dashed"} else {"solid"})
    let p = route.path
    if display != none and display.gaps.at(index).len() > 0 {
      for chunk in split-at-crossings(display.paths.at(index), display.gaps.at(index)) {
        line(..chunk, stroke: s)
      }
    } else if route.at("particle", default: "scalar") == "photon" {
      line(..wave(p), stroke: s)
    } else if p.kind == "line" {
      line(..p.points, stroke: s)
    } else if p.kind == "cubic" {
      bezier(p.points.first(), p.points.last(), p.points.at(1), p.points.at(2), stroke: s)
    } else if p.kind == "arc" {
      arc(p.points.first(), start: p.start, delta: p.delta, radius: p.radius, stroke: s)
    } else {
      scope({
        translate(p.origin)
        rotate(p.angle - 90deg)
        circle((0, p.size), radius: (p.size * p.aspect, p.size), stroke: s)
      })
    }
    if route.at("arrow", default: false) {
      let arrow-t = 0.5
      if display != none {
        let safe = (0.5, 0.35, 0.65, 0.25, 0.75).find(t => display.centers.all(c => distance(point(p, t), c) > 0.35))
        if safe != none { arrow-t = safe }
      }
      let mid = point(p, arrow-t)
      let dir = tangent(p, arrow-t)
      let sign = if route.from <= route.to {1} else {-1}
      let dx = dir.at(0) * sign
      let dy = dir.at(1) * sign
      line((mid.at(0)-0.14*dx+0.075*dy, mid.at(1)-0.14*dy - 0.075*dx),
        (mid.at(0)+0.07*dx, mid.at(1)+0.07*dy),
        (mid.at(0)-0.14*dx - 0.075*dy, mid.at(1)-0.14*dy+0.075*dx), stroke: s)
    }
  }
  for id in result.interactions {
    circle(result.positions.at(id), radius: 0.08, fill: black, stroke: none)
  }
}

#let render(result, unit: 9mm) = cetz.canvas(length: unit, draw-diagram(result))

