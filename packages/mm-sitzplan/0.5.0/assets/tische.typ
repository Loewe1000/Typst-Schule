#import "_vorgaben.typ": *
#show: blatt.with(17cm)
#set text(size: 9pt)
#let zeig(l, titel) = align(center, {
  block(raw(l))
  v(1mm)
  sitzplan(l, cell-width: 1.05cm, cell-height: 0.75cm)
  v(1mm)
  strong(titel)
})
#set raw(theme: none)
#grid(columns: (1fr, 1fr, 1fr), align: bottom,
  zeig("TT.TT\nTT.TT\n..P..", [Doppeltische mit `T`]),
  zeig(".11.\n1oo1\n.11.\n.PP.", [Blocktisch mit `1` und `o`]),
  zeig("TTTT\nT..T\nT..T\n.PP.", [U-Form]),
)
