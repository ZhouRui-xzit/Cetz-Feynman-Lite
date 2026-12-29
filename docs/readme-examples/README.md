# README examples

Each Typst file matches a code block in the project README.

- [Electron self-energy](self-energy.typ) · [Preview](self-energy.svg)
- [Gluon loop](gluon-loop.typ) · [Preview](gluon-loop.svg)
- [Custom vertex](custom-vertex.typ) · [Preview](custom-vertex.svg)
- [Compton s channel](compton-s.typ) · [Preview](compton-s.svg)
- [Compton u channel](compton-u.typ) · [Preview](compton-u.svg)

Use the versioned import after installing the local candidate or after publication.
From the source checkout, replace it with `"../../lib.typ"` when compiling files here.
Run `python3 scripts/readme_examples.py` from the repository root to regenerate
the five examples and the four-loop gluon ladder comparison. Both the
[basic](ladder-basic.svg) and [inferred](ladder-inferred.svg) layouts use
`examples/multiloop-auto.typ` with `--input case=G6`.
These images have a white background for readability in both light and dark themes.
