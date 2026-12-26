// mm-spickzettel 0.5.0: `answers: false` verdeckt `blank`-Stellen vollständig (die
// Antwort steht nicht im Dokument), Text ringsum und Zellen bleiben sichtbar.
// erwartet: Lückenblatt
// erwartet: Die Länge ist
// erwartet: bleibt
// nicht: Geheimwort
// nicht: Absatzantwort
// nicht: Formelantwort
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Lückenblatt], paper: "a5", answers: false)

#topic(title: [Vektoren])[
  #cell(title: [Länge])[
    Die Länge ist #blank[Geheimwort] und bleibt sichtbar. Dazu $x = #blank[$sqrt("Formelantwort")$]$.

    #blank(block: true)[Absatzantwort, der über mehrere Zeilen laufen darf und trotzdem verschwindet, weil er verdeckt wird.]

    Ende #blank(width: 2cm)[Geheimwort]
  ]
]
