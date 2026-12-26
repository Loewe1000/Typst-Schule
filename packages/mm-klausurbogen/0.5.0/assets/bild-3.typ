// README-Bild 3: Kopf eines Bogens nach dem Ergebnisdruck. Seite 1 ist der
// leere Bogen, Seite 3 der Ergebnisdruck; das Bild legt beide übereinander.
#import "@preview/mm-klausurbogen:0.5.0": klausurboegen

#let head = (title: "Physik", subtitle: "Wellen", class: "Q1", teacher: "MÜ", date: "15.05.2026")
#let rows = (
  ("Name", "Note", "A1 a)", "A1 b)", "A2", "A3.1", "A3.2"),
  ("", "", "3", "4", "5", "2", "6"),
  ("Anna Beispiel", "12", "3", "3.5", "4", "2", "5"),
)

#klausurboegen(..head)
#klausurboegen(..head, results: rows, overprint: true, overprint-name: true)
