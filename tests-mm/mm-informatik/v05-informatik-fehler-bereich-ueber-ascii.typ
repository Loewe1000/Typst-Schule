// ascii-table: Bereich endet über 127.
// fehler: mm-informatik.ascii-table: `domains` enthält `"ü"` – das Zeichen steht nicht im ASCII-Code
#import "@preview/mm-informatik:0.5.0": *
#ascii-table(domains: (("a", "ü"),))
