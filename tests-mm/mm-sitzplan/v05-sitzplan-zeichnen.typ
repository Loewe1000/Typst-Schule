// mm-sitzplan: Sitzplan zeichnen mit den allen Parametern.
// erwartet: Anna
// erwartet: Hans
// erwartet: Pult
// erwartet: Platz-A
// erwartet: Vierteldrehung-ok
#import "@preview/mm-sitzplan:0.5.0": sitzplan

#sitzplan(
  "XXXXXX
   TTXXTT
   TTXXTT
   XXXXXX
   XXPPXX",
  names: ("Anna", "Ben", "Clara", "David", "Eva", "Felix", "Greta", "Hans"),
  cell-width: 2cm,
  cell-height: 1.2cm,
  seat-fill: rgb("#d4edda"),
  desk-fill: rgb("#856404"),
  table-fill: none,
  number: true,
)

// Alle Vierteldrehungen gehen durch; leere Namen am Ende stören nicht.
#for winkel in (0deg, 90deg, 180deg, 270deg, -90deg, 360deg) {
  sitzplan("11.22\n11.22\n..P..", names: range(8).map(i => "Platz-" + "ABCDEFGHI".at(i)) + ("", none), rotation: winkel, cell-width: 1.6cm)
}
Vierteldrehung-ok
