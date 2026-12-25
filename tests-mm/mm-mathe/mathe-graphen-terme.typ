// graphen: deutsche Schreibweisen, Polstellen, x: auto, marks.
#import "@preview/mm-mathe:0.5.0": *
#graphen($f(x)=0,5 x^2 - 2$)
#graphen($f(x) = x e^(-x)$, domain: (x: (-1, 5), y: (-1, 1)))
#graphen($x(x-2)$)
#graphen($(x-1)(x+2)$)
#graphen($|x| - 1$)
#graphen($x sin(x)$)
#graphen($1/x$, domain: (x: (-3, 3), y: (-3, 3)))
#graphen($tan(x)$, domain: (x: (-3, 3), y: (-3, 3)))
#graphen($x^2$, domain: auto)
#graphen($x$, marks: ((at: (1, 2)),))
#graphen($x$)
#graphen((term: $x^2$, labels: ((body: $f$, x: 4),)), domain: (x: (-3, 5), y: (-1, 5)))
