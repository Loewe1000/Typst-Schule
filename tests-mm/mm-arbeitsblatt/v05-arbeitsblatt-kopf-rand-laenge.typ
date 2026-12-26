// Eigene Kopfzeile und ein Rand für alle Seiten: Der Text beginnt unter dem Kopf.
// erwartet: Rand 5cm
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T], header: block(height: 3cm)[Kopf], page-settings: (margin: 2cm))
Rand #context { let y = here().position().y; if y > 4.5cm [5cm] else [zu schmal: #y] }
