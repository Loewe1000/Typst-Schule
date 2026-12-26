// Titel mit Zahl davor sind Text, keine Teilaufgabe.
// erwartet: 2\. Blatt
// erwartet: 5\. Klasse
// erwartet: 3\. Teil
// erwartet: a\) eins
// erwartet: b\) zwei
// nicht: a\) Teil|c\)
#import "@schule/arbeitsblatt:0.3.2": *
#show: arbeitsblatt.with(title: [2. Blatt], class: [5. Klasse])
#aufgabe(title: [3. Teil])[
  + eins
  + zwei
]
