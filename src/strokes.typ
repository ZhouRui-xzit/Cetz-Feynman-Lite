#import "paths.typ": frame, add, mul
// Sample once on the complete visible path. Cutting this polyline later keeps
// the original wave phase, taper and cycle count unchanged.
#let stroke-points(route, offset-sign: 1) = {
  let st = route.style
  let length = route.table.length*(route.end - route.start)
  let cycles = calc.max(1, calc.round(length/st.wavelength))
  let steps = int(calc.max(64, cycles*24))
  range(steps+1).map(i => {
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
}
