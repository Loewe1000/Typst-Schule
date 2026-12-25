// tabelle im Blatt: Kopf, Titel und vorgegebene Zellen stehen da, Lösungen in den Zellen nicht.
// erwartet: Messreihe A
// erwartet: Stoff
// erwartet: Wasser
// erwartet: 17
// nicht: GEHEIM
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T], print: true)
#tabelle(header: ([Stoff], [Dichte]), title: [Messreihe A], rows: 3, row-height: 1cm, [Wasser], lsg[GEHEIM], [Zahl], 17)
