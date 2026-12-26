// `[2. Klassenarbeit]` und ein Datum mit Tag sind Text, die Teilaufgaben beginnen bei a).
// erwartet: 2\. Klassenarbeit
// erwartet: 15\. Mai
// erwartet: 3\. Kapitel
// erwartet: 9\. Klasse
// erwartet: a\) eins
// erwartet: b\) zwei
// nicht: \) (Mai|Klassenarbeit|Kapitel|Klasse)
#import "@schule/klassenarbeit:0.3.2": *
#show: klassenarbeit.with(title: [2. Klassenarbeit], subtitle: [3. Kapitel], class: [9. Klasse], date: [15. Mai])
#aufgabe(title: [G])[
  + eins
  + zwei
]
