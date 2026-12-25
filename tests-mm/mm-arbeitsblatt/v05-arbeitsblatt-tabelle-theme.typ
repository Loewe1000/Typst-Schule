// tabelle mit Theme, Titel, Kopfspalte, Streifen, colspan, rowspan und Linie.
// erwartet: Spannung
// erwartet: zwei Zeilen
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T], theme: "leiste")
#tabelle(header: (table.cell(colspan: 2)[Spannung], [Strom]), title: [Titel], striped: true, rows: 3,
  table.cell(rowspan: 2)[zwei Zeilen], [1], [2], [3], table.hline(), [a], [b], [c])
#tabelle(columns: (auto, 1fr), header-column: true, font-size: 9pt, inset: (x: 4pt, y: 2pt), stroke: none, fill: none, [a], [b])
