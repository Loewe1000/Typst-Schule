// trimino: die SVG-Schnittvorlage brach immer ab („cannot apply unary '+' to string").
// erwartet: svg-ok true
#import "/packages/mm-trimino/0.5.0/src/internal.typ": check-point, cut-svg, mark-geometry
#let d = (page-size: (210, 297), marks: mark-geometry(210mm, 297mm), check: check-point(210mm, 297mm), paths: (((0, 0), (10, 0)),))
#let s = cut-svg(d)
#let x = xml(bytes(s)).first()
svg-ok #(x.tag == "svg" and s.contains("<circle cx=\"190\" cy=\"277\" r=\"2.4\"") and s.contains("<polyline points=\"10,10 20,10\""))
