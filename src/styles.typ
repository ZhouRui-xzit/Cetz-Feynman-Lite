// Particle names are configurable drawing conventions, not theory validation.
#let styles = (
  scalar: (line: "dashed", arrow: "none"),
  fermion: (line: "solid", arrow: "forward"),
  photon: (line: "wave", arrow: "none"),
  gluon: (line: "coil", arrow: "none"),
  ghost: (line: "dotted", arrow: "forward"),
  double: (line: "double", arrow: "none"),
)
#let check-style(style) = {
  assert(type(style) == dictionary, message: "style must be a dictionary")
  for key in style.keys() {
    assert(("line", "arrow", "paint", "thickness", "amplitude", "wavelength").contains(key), message: "unknown style option: " + key)
  }
  assert(("solid", "dashed", "dotted", "wave", "coil", "double").contains(style.at("line", default: "solid")), message: "unknown line style")
  assert(("none", "forward", "backward").contains(style.at("arrow", default: "none")), message: "invalid arrow direction")
  for key in ("amplitude", "wavelength") {
    let n = style.at(key, default: 1)
    assert((type(n) == int or type(n) == float) and n > 0 and n < calc.inf, message: "invalid " + key)
  }
  let thickness = style.at("thickness", default: 0.9pt)
  assert(type(thickness) == length and thickness > 0pt, message: "invalid thickness")
  style
}
#let register-style(registry, name, definition) = {
  assert(type(name) == str and name != "", message: "invalid style name")
  assert(not (name in registry), message: "duplicate style name")
  registry.insert(name, check-style(definition))
  registry
}
#let resolve-style(registry, particle, overrides) = {
  assert(particle in registry, message: "unknown particle style: " + particle)
  check-style((line: "solid", arrow: "none", paint: black, thickness: 0.9pt,
    amplitude: 0.085, wavelength: 0.42, ..check-style(registry.at(particle)), ..check-style(overrides)))
}
