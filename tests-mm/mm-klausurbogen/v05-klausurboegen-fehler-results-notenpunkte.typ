// klausurboegen 0.5.0: Notenpunkte außerhalb von 0 bis 15
// fehler: mm-klausurbogen.klausurboegen: `results`: Note `"99"` in der Zeile `Eva` – in Spalte 2 die Notenpunkte als ganze Zahl von 0 bis 15 eintragen
#import "@preview/mm-klausurbogen:0.5.0": klausurboegen
#klausurboegen(title: "P", overprint: true, results: (("N", "Note", "A1", "A2"), ("", "", "4", "6"), ("Eva", "99", "3", "3")))
