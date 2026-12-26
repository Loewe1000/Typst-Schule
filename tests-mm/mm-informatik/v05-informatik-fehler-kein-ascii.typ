// ascii-table: Zeichen außerhalb von ASCII standen kommentarlos in der Tabelle.
// fehler: mm-informatik.ascii-table: `domains` enthält `"ä"` – das Zeichen steht nicht im ASCII-Code
#import "@preview/mm-informatik:0.5.0": *
#ascii-table(domains: ("a", "ä"))
