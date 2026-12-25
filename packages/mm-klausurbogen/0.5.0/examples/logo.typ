#import "@preview/mm-klausurbogen:0.5.0": klausurboegen

// Eigenes Logo als Inhalt übergeben (hier eine einfache Form statt einer Bilddatei).
// Mit einer Datei: logo: image("logo.svg")
#klausurboegen(
  title: "Mathematik",
  subtitle: "Klausur 1",
  class: "Q2",
  teacher: "AB",
  date: "12.06.2026",
  logo: circle(radius: 5mm, fill: blue),
)
