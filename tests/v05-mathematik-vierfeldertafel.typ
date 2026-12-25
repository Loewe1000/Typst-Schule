// mathematik 0.5.0: Summen werden berechnet, leere Felder bleiben leer.
// erwartet: gesund 18 62 80
// erwartet: gesamt 30 70 100
// erwartet: 0,12 0,2
#import "@schule/mathematik:0.5.0": *

#vierfeldertafel((12, 8), (18, 62), row-labels: ([krank], [gesund]), column-labels: ([Test +], [Test −]), selected: ((1, 1),))

#vierfeldertafel((0.12, none, 0.2), (none, none, none), (0.3, none, 1))

#vierfeldertafel((1, 2), (3, 4), total: none)
