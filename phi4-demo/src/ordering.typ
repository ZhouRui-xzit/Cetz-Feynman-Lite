// Exhaustive circular ordering, bounded to six vertices (at most 120 orders).
// Counts alternating chord endpoints; parallel edges do not cross one another.
#let permutations(items) = {
  if items.len() == 0 { ((),) } else {
    items.enumerate().map(((i, item)) => {
      let rest = items
      let _ = rest.remove(i)
      permutations(rest).map(tail => (item,) + tail)
    }).fold((), (all, group) => all + group)
  }
}
#let crossing-count(order, edges) = {
  let n = 0
  for (i, e) in edges.enumerate() {
    let a = order.position(id => id == e.from)
    let b = order.position(id => id == e.to)
    let lo = calc.min(a, b)
    let hi = calc.max(a, b)
    for f in edges.slice(i + 1) {
      if not (e.from, e.to).contains(f.from) and not (e.from, e.to).contains(f.to) {
        let c = order.position(id => id == f.from)
        let d = order.position(id => id == f.to)
        if (lo < c and c < hi) != (lo < d and d < hi) { n += 1 }
      }
    }
  }
  n
}
#let circular-order(initial, edges) = {
  let best = initial
  let best-score = none
  for tail in permutations(initial.slice(1)) {
    let order = (initial.first(),) + tail
    let crossings = crossing-count(order, edges)
    let span = edges.fold(0, (s, e) => {
      let d = calc.abs(order.position(id => id == e.from) - order.position(id => id == e.to))
      s + calc.min(d, order.len() - d) * if e.at("particle", default: "scalar") == "scalar" {2} else {1}
    })
    let score = (crossings, span)
    if best-score == none or crossings < best-score.first() or (crossings == best-score.first() and span < best-score.last()) {
      best = order
      best-score = score
    }
  }
  (order: best, crossings: best-score.first())
}
