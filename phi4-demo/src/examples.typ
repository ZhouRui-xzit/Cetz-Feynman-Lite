#let vertex(id, role: "interaction") = (id: id, role: role)
#let edge(id, a, b, style: "solid", bend: auto, ..options) = {
  assert(options.pos().len() == 0)
  for key in options.named().keys() {
    assert(("loop-size", "loop-aspect", "loop-angle").contains(key), message: "unknown edge option: " + key)
  }
  (id: id, from: a, to: b, style: style, bend: bend, ..options.named())
}
#let contact = (
  vertices: (vertex("v"), vertex("i1", role: "incoming"), vertex("i2", role: "incoming"), vertex("o1", role: "outgoing"), vertex("o2", role: "outgoing")),
  edges: (edge("a", "i1", "v"), edge("b", "i2", "v"), edge("c", "v", "o1"), edge("d", "v", "o2")),
)
#let bubble = (
  vertices: (vertex("v1"), vertex("v2"), vertex("i1", role: "incoming"), vertex("i2", role: "incoming"), vertex("o1", role: "outgoing"), vertex("o2", role: "outgoing")),
  edges: (edge("a", "i1", "v1"), edge("b", "i2", "v1"), edge("c", "v2", "o1"), edge("d", "v2", "o2"), edge("p1", "v1", "v2"), edge("p2", "v2", "v1")),
)
#let tadpole = (
  vertices: (vertex("v"), vertex("i", role: "incoming"), vertex("o", role: "outgoing")),
  edges: (edge("a", "i", "v"), edge("b", "v", "o"), edge("p", "v", "v")),
)
#let sunset = (
  vertices: (vertex("v1"), vertex("v2"), vertex("i", role: "incoming"), vertex("o", role: "outgoing")),
  edges: (edge("a", "i", "v1"), edge("b", "v2", "o"), edge("p1", "v1", "v2"), edge("p2", "v2", "v1"), edge("p3", "v1", "v2")),
)
#let cases = (("Contact", contact), ("Bubble", bubble), ("Tadpole", tadpole), ("Sunset", sunset))
