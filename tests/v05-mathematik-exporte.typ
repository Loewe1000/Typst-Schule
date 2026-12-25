// mathematik 0.5.0: die öffentliche Oberfläche ist genau diese Namensmenge.
// erwartet: baumdiagramm, dreieck, geogebra-algebra, geogebra-cell, geogebra-style, graphen,
// erwartet: internal, kreisdiagramm, netz, pyramide, quader, rechter-winkel, saeulendiagramm,
// erwartet: steckbrief, umformung, vierfeldertafel, winkelbogen, zahlenstrahl
// erwartet: Anzahl 18
// erwartet: geogebra-approximate-button, geogebra-menu-button, geogebra-palette
#import "@schule/mathematik:0.5.0" as mathematik

#let namen = dictionary(mathematik).keys().sorted()
#for teil in namen.chunks(6) [#teil.join(", "), \ ]
#namen.slice(6, 13).join(", "), \
#namen.slice(13).join(", ") \
Anzahl #namen.len()

#dictionary(mathematik.internal).keys().sorted().join(", ")
