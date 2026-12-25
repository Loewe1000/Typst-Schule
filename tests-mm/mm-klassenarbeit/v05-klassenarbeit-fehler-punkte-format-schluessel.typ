// fehler: mm-klassenarbeit.klassenarbeit: `points-format.aufgabe` heißt jetzt `points-format.task`
#import "@preview/mm-klassenarbeit:0.5.0": *
#show: klassenarbeit.with(points-format: (aufgabe: p => [#p]))
