// `[2. Klassenarbeit]` und ein Datum mit Tag sind Text, die Teilaufgaben beginnen bei a).
// erwartet: 15\. Nov
// erwartet: 2\. Klassenarbeit
// erwartet: 3\. Kapitel
// erwartet: Zeit: 2\. Stunde
// erwartet: a\) eins
// erwartet: b\) zwei
// nicht: a\) Klassenarbeit|a\) November|c\)
#import "@preview/mm-klassenarbeit:0.5.0": *
#show: klassenarbeit.with(title: [2. Klassenarbeit], subtitle: [3. Kapitel], class: [9a], date: [15. Nov. 2026], info-table: (([Zeit], [2. Stunde]),))
#aufgabe(title: [G])[
  + eins
  + zwei
]
