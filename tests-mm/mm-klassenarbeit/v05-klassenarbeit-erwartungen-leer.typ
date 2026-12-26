// Ohne `erwartung(…)` gibt es keine Seite „Erwartungshorizont“.
// erwartet: BLATT-1
// nicht: BLATT-2
#import "@preview/mm-klassenarbeit:0.5.0": *
#show: klassenarbeit.with(title: [Arbeit], expectations: true, page-settings: (background: context [BLATT-#here().page()]))
#aufgabe[Text #loesung[L]]
