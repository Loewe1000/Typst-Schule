// klausurboegen 0.5.0: als Show-Regel benutzt (der Dokumentrumpf ist ein Positionsargument)
// fehler: mm-klausurbogen.klausurboegen: 1 Positionsargument, erlaubt ist keines – `klausurboegen` nimmt keinen Rumpf – Werte benannt schreiben und als `#klausurboegen(title: …)` aufrufen, nicht mit `#show:`
#import "@preview/mm-klausurbogen:0.5.0": *
#show: klausurboegen.with(title: "P")
