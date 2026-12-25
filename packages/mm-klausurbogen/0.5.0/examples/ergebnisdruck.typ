#import "@preview/mm-klausurbogen:0.5.0": klausurboegen

// Zeilen wie aus csv("ergebnisse.csv"): Kopfzeile, Maximalpunkte, je Schüler eine Zeile.
#let rows = (
  ("Name", "Note", "A1 a)", "A1 b)", "A2", "A3.1", "A3.2"),
  ("", "", "3", "4", "5", "2", "6"),
  ("Anna Beispiel", "12", "3", "3.5", "4", "2", "5"),
  ("Ben Muster", "1", "1", "", "2", "0", "1"),
)

#klausurboegen(
  title: "Physik",
  subtitle: "Wellen",
  class: "Q1",
  teacher: "MÜ",
  date: "15.05.2026",
  results: rows,
  overprint: true,
)
