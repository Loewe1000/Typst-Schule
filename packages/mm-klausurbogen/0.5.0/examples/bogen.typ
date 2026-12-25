#import "@preview/mm-klausurbogen:0.5.0": klausurboegen

// leerer Bogen mit Kopf
#klausurboegen(
  title: "Physik",
  subtitle: "Schwingungen und Wellen",
  teacher: "MÜ",
  class: "Q1",
  date: "15.05.2026",
)

// liniert, Korrekturrand an der Falz
#klausurboegen(title: "Deutsch", pattern: "lines", correction-margin-side: "inside")

// Blankobogen ohne Kopf
#klausurboegen()
