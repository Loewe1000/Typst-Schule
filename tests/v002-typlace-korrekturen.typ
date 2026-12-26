// typlace 0.0.2 und 0.0.1: Namen nie still einem anderen Kind zuordnen, Pult
// verdeckt keine Plätze, Vorgaben gelten für ganze Gruppen, Verneinungen
// zählen als erfüllt, csv-Zeilen und kurze Einträge gehen.
// erwartet: namen-ok true
// erwartet: gruppe-ok true
// erwartet: position-ok true
// erwartet: kurz-ok true
// erwartet: csv-ok true
// erwartet: Pult Anna Ben Pult
// erwartet: Pult Carl Dora Pult
#import "@schule/typlace:0.0.2": sitzordnung, typlace, wunschliste
#import "@schule/typlace:0.0.1" as alt
#let lies(e) = wunschliste("Anna Meier||" + e + "\nBen Fischer||\nClara Weiß||\nClara Voss||", streng: false)
#let wunsch(e) = lies(e).schueler.first().wuensche

namen-ok #(
  wunsch("Ben") == ("Ben Fischer",) and wunsch("Clara W.") == ("Clara Weiß",)
    and ("Ben Müller", "Clara", "Clara Z.").all(n => wunsch(n) == ())
    and lies("!Ben Müller").schueler.first().ablehnungen == ()
    and lies("Clara").hinweise.first().contains("Clara Weiß und Clara Voss")
)
#let p = sitzordnung("11.22.33\n11.22.33", "A||B|C\nB||A|C\nC||A|B", versuche: 20, vorgaben: (getrennt: (("A", "B", "C"),)))

gruppe-ok #(("A", "B", "C").map(n => p.geo.plaetze.at(p.namen.position(x => x == n)).tisch).dedup().len() == 3)
#let q = sitzordnung("11.22\n11.22", "A|!v|\nB|nicht hinten|\nC|v|", versuche: 5)

position-ok #(q.statistik.position-erfuellt == 2 and q.statistik.position-gesamt == 3)

kurz-ok #(sitzordnung("TT", (schueler: ((name: "A", wuensche: ("B",)), (name: "B"))), motor: "typst", versuche: 1).namen.sorted() == ("A", "B"))

csv-ok #(sitzordnung("TT.TT", csv(bytes("Name,Position,Wunsch\nUwe,l,Ina\nIna,r,Uwe")), versuche: 5).statistik.wuensche-erfuellt == 2)
#typlace("PP.TT.PP", namen: ("Anna", "Ben"), tisch-breite: 1.6cm)
#alt.typlace("PPXTTXPP", namen: ("Carl", "Dora"), tisch-breite: 1.6cm)
