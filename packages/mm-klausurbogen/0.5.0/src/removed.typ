// Alte Funktionsnamen als abbrechende Stubs.

#import "internal/check.typ": fail, stub

#let klausurbögen = stub("mm-klausurbogen", "klausurbögen", "klausurboegen")

// `bogen-seiten` und `klausurbogen-arbeit` (Ast 0.0.4) haben für Dokumente
// keinen Nachfolger mit eigenem Namen: Die Arbeit direkt auf dem Bogen
// schaltet `klassenarbeit` aus `@preview/mm-klassenarbeit` ein. Deshalb „gibt es nicht mehr" statt „heißt jetzt".
#let bogen-seiten(..args) = fail(
  "mm-klausurbogen",
  "bogen-seiten",
  "`bogen-seiten` gibt es nicht mehr – die Arbeit direkt auf dem Bogen schaltet `klassenarbeit(answer-sheet-pages: …)` aus `mm-klassenarbeit` ein",
)
#let klausurbogen-arbeit(..args) = fail(
  "mm-klausurbogen",
  "klausurbogen-arbeit",
  "`klausurbogen-arbeit` gibt es nicht mehr – `#show: klassenarbeit.with(answer-sheet-pages: true)` aus `mm-klassenarbeit` schreiben",
)
