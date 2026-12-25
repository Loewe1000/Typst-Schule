// ankreuztabelle mit Theme, Streifen, eigenem Kopf, eigenen Spalten, ohne Kopf.
// erwartet: Gerät
// erwartet: Vermutung
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T], theme: "klar", solutions: "in-place")
#ankreuztabelle(choices: ([Wärme], [Licht]), header: ([Gerät], [Wärme], [Licht]), striped: true, row-height: 0.8cm,
  ([Lampe], ([Licht], [Wärme])), ([Heizung], [Wärme]))
#ankreuztabelle(choices: ([ja], [nein]), header: none, columns: (3cm, 1fr, 1fr), font-size: 9pt, ([Vermutung], none))
