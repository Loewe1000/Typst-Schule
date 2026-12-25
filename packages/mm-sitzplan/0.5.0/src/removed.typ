// Alte Funktionsnamen bis 0.0.2. Jeder Aufruf bricht mit „heißt jetzt" ab.
// Die Datei ist vom Namens-Lint ausgenommen.

#import "internal/check.typ": stub

// umbenannte öffentliche Funktionen
#let sitzplan-bericht = stub("mm-sitzplan", "sitzplan-bericht", "seating-report")
#let sitzplan-kennzahlen = stub("mm-sitzplan", "sitzplan-kennzahlen", "seating-summary")
#let sitzplan-ergebnis = stub("mm-sitzplan", "sitzplan-ergebnis", "seating-result")

// Einlesen und Prüfen: `wunschliste` erledigt beides in einem Schritt
#let schueler-lesen = stub("mm-sitzplan", "schueler-lesen", "wunschliste")
#let schueler-pruefen = stub("mm-sitzplan", "schueler-pruefen", "wunschliste")

// nach `internal` gewandert (keine zugesicherte Schnittstelle)
#let ist-frei = stub("mm-sitzplan", "ist-frei", "internal.is-free")
#let ist-pult = stub("mm-sitzplan", "ist-pult", "internal.is-desk")
#let ist-koerper = stub("mm-sitzplan", "ist-koerper", "internal.is-table")
#let ist-platz = stub("mm-sitzplan", "ist-platz", "internal.is-seat")
#let koerper-zellen = stub("mm-sitzplan", "koerper-zellen", "internal.table-cells")
#let plaetze-analysieren = stub("mm-sitzplan", "plaetze-analysieren", "internal.analyze-layout")
#let wasm-suchen = stub("mm-sitzplan", "wasm-suchen", "internal.wasm-search")
#let bewerte = stub("mm-sitzplan", "bewerte", "internal.score-plan")
#let kontext-erstellen = stub("mm-sitzplan", "kontext-erstellen", "internal.build-problem")
#let normalisiere-vorgaben = stub("mm-sitzplan", "normalisiere-vorgaben", "internal.normalize-constraints")
#let platz-von-schueler = stub("mm-sitzplan", "platz-von-schueler", "internal.seat-of-students")
#let punkte-schueler = stub("mm-sitzplan", "punkte-schueler", "internal.student-score")
#let punkte-wert = stub("mm-sitzplan", "punkte-wert", "internal.student-points")
#let tausch-delta = stub("mm-sitzplan", "tausch-delta", "internal.swap-delta")
#let statistik = stub("mm-sitzplan", "statistik", "internal.statistics")
