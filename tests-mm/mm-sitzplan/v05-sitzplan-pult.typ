// mm-sitzplan: ein geteiltes oder gewinkeltes Pult verdeckt keine Sitzplätze.
// erwartet: Anna
// erwartet: Ben
// erwartet: Frida
// erwartet: Gustav
// erwartet: Hugo
// erwartet: Pult Anna Ben Pult
#import "@preview/mm-sitzplan:0.5.0": sitzplan
#sitzplan("PP.TT.PP\nTT.TT.TT", names: ("Anna", "Ben", "C", "D", "E", "F", "G", "H"), cell-width: 1.6cm)
#for w in (0deg, 90deg) { sitzplan("PPP\nPT.\nPT.", names: ("Frida", "Gustav"), rotation: w) }
#sitzplan("P.P\n.T.", names: ("Hugo",))
