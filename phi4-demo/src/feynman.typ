// CeTZ-facing entry point. Each tuple is (from, to[, options]).
#import "layout.typ": layout
#import "render.typ": draw-diagram

#let diagram-data(..connections, incoming: (), outgoing: (), style: "solid", theory: "phi4") = {
  assert(connections.named() == (:), message: "unknown feynman option")
  assert(not incoming.any(id => outgoing.contains(id)), message: "external roles overlap")
  let edges = connections.pos().enumerate().map(((i, pair)) => {
    assert(type(pair) == array and (2, 3).contains(pair.len()),
      message: "connection must be (from, to[, options])")
    let options = if pair.len() == 3 {pair.at(2)} else {(:)}
    assert(type(options) == dictionary, message: "connection options must be a dictionary")
    for key in options.keys() {
      assert(("style", "particle", "bend", "loop-size", "loop-aspect", "loop-angle").contains(key),
        message: "unknown connection option: " + key)
    }
    (id: "edge-" + str(10000 + i), from: pair.at(0), to: pair.at(1), style: style, ..options)
  })
  let ids = edges.map(e => (e.from, e.to)).flatten().dedup()
  assert((incoming + outgoing).all(id => ids.contains(id)), message: "unknown external vertex")
  let vertices = ids.map(id => (id: id, role:
    if incoming.contains(id) {"incoming"}
    else if outgoing.contains(id) {"outgoing"}
    else {"interaction"}))
  layout(vertices, edges, theory: theory)
}

#let feynman(..args) = draw-diagram(diagram-data(..args))

