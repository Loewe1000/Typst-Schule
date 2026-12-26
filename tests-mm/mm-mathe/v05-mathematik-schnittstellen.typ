// mm-mathe 0.5.0: Schnitt- und Berührstellen, Zahlen von Hand nachgerechnet.
#import "/packages/mm-mathe/0.5.0/src/functions.typ": find-intersections, to-function
#let stellen(f, g, von, bis) = find-intersections(to-function(f), to-function(g), von, bis, count: 200)
#let pruefe(f, g, von, bis, soll, beruehrt) = {
  let ist = stellen(f, g, von, bis)
  assert.eq(ist.len(), soll.len(), message: repr(f) + ": " + repr(ist))
  for (i, s) in soll.enumerate() { assert(calc.abs(ist.at(i).x - s) < 1e-6, message: repr(ist)) }
  assert.eq(ist.map(s => s.touching), beruehrt)
}
#pruefe($x^2 (x - 3)$, $0$, -2, 4, (0, 3), (true, false))
#pruefe($(x - 1.234)^2$, $0$, -2, 4, (1.234,), (true,))
#pruefe($x^2$, $2 x - 1$, -3, 3, (1,), (true,))
#pruefe($x^2$, $x + 2$, -3, 3, (-1, 2), (false, false))
#pruefe($x^3$, $0$, -2.03, 3, (0,), (false,))
#pruefe($|x - 0.7|$, $0$, -2, 3, (0.7,), (true,))
#pruefe($1/x$, $0$, -2, 3.1, (), ())
#pruefe($x^2 + 0.001$, $0$, -2, 3, (), ())
#pruefe($ln(x)$, $0$, -2, 3, (1,), (false,))
#pruefe($sqrt(x)$, $x$, -1, 3, (0, 1), (false, false))
