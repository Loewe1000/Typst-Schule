// typlace: ein geteiltes oder gewinkeltes Pult verdeckt keine Sitzplätze.
// erwartet: Anna
// erwartet: Ben
// erwartet: Frida
// erwartet: Gustav
// erwartet: Hugo
// erwartet: Pult Anna Ben Pult
#import "@schule/typlace:0.5.0": typlace
#typlace("PP.TT.PP\nTT.TT.TT", names: ("Anna", "Ben", "C", "D", "E", "F", "G", "H"), cell-width: 1.6cm)
#for w in (0deg, 90deg) { typlace("PPP\nPT.\nPT.", names: ("Frida", "Gustav"), rotation: w) }
#typlace("P.P\n.T.", names: ("Hugo",))
