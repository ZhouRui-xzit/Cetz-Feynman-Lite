#import "@preview/cetz:0.5.2"
#import "feynman.typ": feynman

#set page(width: 150mm, height: auto, margin: 12mm)
#set text(size: 11pt)

= Sunset
#cetz.canvas(length: 9mm, {
  feynman(
    ("i", "a"),
    ("a", "b"),
    ("a", "b"),
    ("a", "b"),
    ("b", "o"),
    incoming: ("i",), outgoing: ("o",),
  )
})

= Tadpole — tilted ellipse
#cetz.canvas(length: 9mm, {
  feynman(
    ("i", "v"),
    ("v", "v", (loop-aspect: 0.8, loop-angle: 90deg)),
    ("v", "o"),
    incoming: ("i",), outgoing: ("o",),
  )
})

= Bubble — custom bend
#cetz.canvas(length: 9mm, {
  feynman(
    ("i1", "a"), ("i2", "a"),
    ("a", "b", (bend: 0.7)),
    ("a", "b", (bend: -0.7)),
    ("b", "o1"), ("b", "o2"),
    incoming: ("i1", "i2"), outgoing: ("o1", "o2"),
    style: "dashed",
  )
})

= Contact — alongside CeTZ drawing
#cetz.canvas(length: 9mm, {
  import cetz.draw: *
  scope({
    translate((1, 0))
    feynman(
      ("i1", "v"), ("i2", "v"),
      ("v", "o1"), ("v", "o2"),
      incoming: ("i1", "i2"), outgoing: ("o1", "o2"),
    )
    content((0, -1.3), [$phi^4$])
  })
})
