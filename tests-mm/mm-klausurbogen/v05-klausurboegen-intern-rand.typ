// klausurboegen 0.5.0: answer-sheet-pages: `rand` und `unten` sind `margin`
// fehler: mm-klausurbogen.internal.answer-sheet-pages: `rand` gibt es nicht mehr – der Seitenrand steht in `margin: (top:, bottom:, x:)`
#import "@preview/mm-klausurbogen:0.5.0": *
#internal.answer-sheet-pages(rand: 1cm).page.paper
