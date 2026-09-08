#import "sqed-cases.typ": case, photon
#let cycle(ids) = ids.enumerate().map(((i, id)) => (id, ids.at(calc.rem(i + 1, ids.len()))))
#let cases = (
  case("1-loop / box, scrambled vertex IDs", 1, (
    ..cycle(("a", "d", "b", "c")),
    ("i1", "a", photon), ("i2", "b", photon), ("c", "o1", photon), ("d", "o2", photon),
  ), incoming: ("i1", "i2"), outgoing: ("o1", "o2")),
  case("1-loop / six-photon hexagon", 1, (
    ..cycle(("a", "d", "b", "f", "c", "e")),
    ("i1", "a", photon), ("i2", "b", photon), ("i3", "c", photon),
    ("d", "o1", photon), ("e", "o2", photon), ("f", "o3", photon),
  ), incoming: ("i1", "i2", "i3"), outgoing: ("o1", "o2", "o3")),
  case("2-loop / ladder double box", 2, (
    ("i1", "a"), ("a", "b"), ("b", "c"), ("c", "o1"),
    ("i2", "f"), ("f", "e"), ("e", "d"), ("d", "o2"),
    ("a", "f", photon), ("b", "e", photon), ("c", "d", photon),
  ), incoming: ("i1", "i2"), outgoing: ("o1", "o2")),
  case("2-loop / crossed ladder attachment", 2, (
    ("i1", "a"), ("a", "b"), ("b", "c"), ("c", "o1"),
    ("i2", "f"), ("f", "e"), ("e", "d"), ("d", "o2"),
    ("a", "d", photon), ("b", "e", photon), ("c", "f", photon),
  ), incoming: ("i1", "i2"), outgoing: ("o1", "o2")),
  case("2-loop / box with photon correction", 2, (
    ..cycle(("a", "b", "c", "d", "e", "f")),
    ("b", "e", photon),
    ("i1", "a", photon), ("i2", "c", photon), ("d", "o1", photon), ("f", "o2", photon),
  ), incoming: ("i1", "i2"), outgoing: ("o1", "o2")),
  case("3-loop / nested rainbow", 3, (
    ("i", "a"), ("a", "b"), ("b", "c"), ("c", "d"), ("d", "e"), ("e", "f"), ("f", "o"),
    ("a", "f", photon), ("b", "e", photon), ("c", "d", photon),
  )),
  case("3-loop / crossed photon chords", 3, (
    ..cycle(("a", "b", "c", "d")), ("a", "c", photon), ("b", "d", photon),
  ), incoming: (), outgoing: ()),
  case("3-loop / mixed seagull vertices", 3, (
    ..cycle(("a", "b", "c", "d")), ("a", "c", photon), ("b", "d", photon),
    ("i", "a", photon), ("c", "o", photon),
  )),
  case("4-loop / K3,3 vacuum stress", 4, (
    ..cycle(("a", "b", "c", "d", "e", "f")),
    ("a", "d", photon), ("b", "e", photon), ("c", "f", photon),
  ), incoming: (), outgoing: ()),
)
