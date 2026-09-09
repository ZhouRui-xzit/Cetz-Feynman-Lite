// Run from the repository root:
// typst compile examples/qed.typ output/qed.pdf --root .
// typst compile examples/qed.typ output/qed-{p}.png --format png --ppi 160 --root .
#import "@preview/cetz:0.5.2"
#import "../lib.typ": feynman

#set page(width: auto, height: auto, margin: 10mm)
#set text(size: 10pt)

// Tree-level QED: e⁻(p₁) + μ⁻(p₂) → e⁻(p₃) + μ⁻(p₄).
// This is the t-channel photon-exchange diagram. Time runs left to right.
// Both external species use the fermion preset; their labels distinguish them.
// feynman returns CeTZ drawing elements, so native CeTZ content can be added
// in the same canvas without diagram-data or a separate render wrapper.
#cetz.canvas(length: 10mm, {
  import cetz.draw: *

  content((0, 3.6), [*QED: electron–muon scattering*])
  content((0, 3.05), $e^- (p_1) + mu^- (p_2) -> e^- (p_3) + mu^- (p_4)$)

  feynman(
    // Electron line: particle flow and momentum both follow from → to.
    (
      "e-in",
      "v-e",
      (
        particle: "fermion",
        momentum: (label: $p_1$, side: "left"),
      ),
    ),
    (
      "v-e",
      "e-out",
      (
        particle: "fermion",
        momentum: (label: $p_3$, side: "left"),
      ),
    ),

    // Muon line: put its momentum annotations below the diagram.
    (
      "mu-in",
      "v-mu",
      (
        particle: "fermion",
        momentum: (label: $p_2$, side: "right"),
      ),
    ),
    (
      "v-mu",
      "mu-out",
      (
        particle: "fermion",
        momentum: (label: $p_4$, side: "right"),
      ),
    ),

    // The photon has no particle-flow arrow. Its independent momentum arrow
    // points downward: q = p₁ − p₃ = p₄ − p₂.
    (
      "v-e",
      "v-mu",
      (
        particle: "photon",
        label: $gamma$,
        label-offset: -0.35,
        momentum: (label: $q$, direction: "forward", side: "left", offset: 0.4),
      ),
    ),

    // No vertex coordinates: roles and connectivity determine the two rows.
    // label-offset only positions text relative to its automatically placed vertex.
    vertices: (
      (id: "e-in", role: "incoming", label: $e^-$, label-offset: (-0.4, 0)),
      (id: "e-out", role: "outgoing", label: $e^-$, label-offset: (0.4, 0)),
      (id: "mu-in", role: "incoming", label: $mu^-$, label-offset: (-0.4, 0)),
      (id: "mu-out", role: "outgoing", label: $mu^-$, label-offset: (0.4, 0)),
      (id: "v-e"),
      (id: "v-mu"),
    ),
  )

  // Ordinary CeTZ elements compose with the Feynman drawing.
  content((0, -3), $q = p_1 - p_3 = p_4 - p_2 quad t = q^2$)
  content((0, -3.65), [Tree level · time runs from left to right])
})

#pagebreak()

// Compton scattering, tree-level s-channel contribution.
// The full tree-level amplitude also includes the u-channel diagram.
// All vertices are placed automatically; time runs left to right.
#cetz.canvas(length: 10mm, {
  import cetz.draw: *

  content((0, 2.4), [*QED: Compton scattering — s channel*])
  content((0, 1.85), $e^- (p_1) + gamma (p_2) -> e^- (p_3) + gamma (p_4)$)

  feynman(
    // Incoming electron below and photon above; annotations face outward.
    (
      "e-in",
      "v-e",
      (
        particle: "fermion",
        momentum: (label: $p_1$, side: "right"),
      ),
    ),
    (
      "p-in", // incoming photon
      "v-e",
      (
        particle: "photon",
        momentum: (label: $p_2$, side: "left"),
      ),
    ),

    // Outgoing momentum and electron flow point away from the second vertex.
    (
      "v-out",
      "e-out",
      (
        particle: "fermion",
        momentum: (label: $p_3$, side: "right"),
      ),
    ),
    (
      "v-out",
      "p-out",
      (
        particle: "photon",
        momentum: (label: $p_4$, side: "left"),
      ),
    ),

    // The internal propagator is an electron: k = p₁ + p₂ = p₃ + p₄.
    (
      "v-e",
      "v-out",
      (
        particle: "fermion",
        momentum: (label: $k$, direction: "forward", side: "right", offset: 0.35),
      ),
    ),

    // Incoming legs share the first vertex; outgoing legs share the second.
    // label-offset only positions text relative to its automatically placed vertex.
    vertices: (
      (id: "e-in", role: "incoming", label: $e^-$, label-offset: (-0.4, 0)),
      (id: "e-out", role: "outgoing", label: $e^-$, label-offset: (0.4, 0)),
      (id: "p-in", role: "incoming", label: $gamma$, label-offset: (-0.4, 0)),
      (id: "p-out", role: "outgoing", label: $gamma$, label-offset: (0.4, 0)),
      (id: "v-e"),
      (id: "v-out"),
    ),
  )

  // Ordinary CeTZ elements compose with the Feynman drawing.
  content((0, -1.9), $k = p_1 + p_2 = p_3 + p_4 quad s = k^2$)
  content((0, -2.55), [Tree-level s-channel contribution])
})
