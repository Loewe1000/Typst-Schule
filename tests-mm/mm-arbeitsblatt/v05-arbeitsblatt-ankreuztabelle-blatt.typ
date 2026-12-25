// ankreuztabelle im Blatt: Kopf, Nummern und Aussagen stehen da, kein Kreuz.
// erwartet: Aussage
// erwartet: richtig
// erwartet: KUPFER-LEITET
// erwartet: 2 GLAS
// nicht: ×
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T], print: true)
#ankreuztabelle(number: true, ([KUPFER-LEITET], true), ([GLAS], false))
