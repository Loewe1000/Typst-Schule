// mm-sitzplan: unbekannte Option mit Tippfehlervorschlag.
// fehler: mm-sitzplan.sitzplan: unbekannter Parameter `cell-widht` – meintest du `cell-width`?
#import "@preview/mm-sitzplan:0.5.0": *
#let layout = "TT.TT\nTT.TT\n..P.."
#let wishes = "Anna||Ben\nBen||Anna"

#sitzplan(layout, cell-widht: 2cm)
