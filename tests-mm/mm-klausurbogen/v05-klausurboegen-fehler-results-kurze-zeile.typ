// klausurboegen 0.5.0: Zeile mit fehlender Zelle (früher rutschte die Summe unter A2)
// fehler: mm-klausurbogen.klausurboegen: `results`: die Zeile `Eva` ist zu kurz, ihr fehlt eine Zelle zur Spalte `A2`
#import "@preview/mm-klausurbogen:0.5.0": klausurboegen
#klausurboegen(title: "P", overprint: true, results: (("N", "Note", "A1", "A2"), ("", "", "4", "6"), ("Eva", "9", "3")))
