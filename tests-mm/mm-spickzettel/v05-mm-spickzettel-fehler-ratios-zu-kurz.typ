// Zu kurze Liste nebeneinander.
// fehler: mm-spickzettel.cell-columns: `ratios` hat 1 Eintrag für 2 Inhalte
#import "@preview/mm-spickzettel:0.5.0": *

#cell-columns(ratios: (1fr,))[#cell[a]][#cell[b]]
