// ankreuztabelle in der Lösung mit allen Antwortformen: Wahlmöglichkeit als Inhalt
// und als Text, mehrere Kreuze, kein Kreuz. Die Kreuze sind gezeichnet (kein
// Text); ihre Lage ist im Handbuchbeispiel zu sehen.
// erwartet: KUPFER
// erwartet: OHNE-KREUZ
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T], solutions: "in-place", print: true)
#ankreuztabelle(choices: ([Leiter], [Isolator]),
  ([KUPFER], [Leiter]), ([Glas], "Isolator"), ([Beides], ([Leiter], [Isolator])), ([OHNE-KREUZ], none))
