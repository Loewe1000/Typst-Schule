// mm-raster 0.5.0: liniert mit margin, numbered und style "schreiblinien" (fest und flexibel)
// erwartet: Rand und Nummern
// erwartet: Schreiblinien
// erwartet: Flexibel
// erwartet: Rand schmal
#import "@preview/mm-raster:0.5.0": *
#set page(paper: "a5", height: 28cm)
Rand und Nummern
#liniert(3, margin: true, numbered: true)
Rand schmal
#liniert(2, margin: 1cm, numbered: true, width: 10cm, items: ([Name:], [Datum:]))
#liniert(2, numbered: true)
#liniert(2, margin: false, numbered: false)
Schreiblinien
#liniert(3, style: "schreiblinien", line-height: 1.2cm, margin: true)
#liniert(items: ([Wort:],), style: "schreiblinien")
Flexibel
#liniert(1fr, style: "schreiblinien", margin: true, numbered: true)
#liniert(1fr, numbered: true)
