// mm-sitzplan: Pultbeschriftung ändern oder weglassen; `auto`-Zellen und ein Raum ohne Tischplatte gehen durch.
// erwartet: Teacher
// erwartet: Front
// nicht: Pult
#import "@preview/mm-sitzplan:0.5.0": sitzplan
#sitzplan("TT.TT\n..P..", desk-label: [Teacher])
#sitzplan("TT.TT\n..P..", desk-label: "Front", desk-fill: yellow, table-fill: none)
#sitzplan("TT.TT\n..P..", desk-label: none, cell-width: auto, cell-height: auto)
