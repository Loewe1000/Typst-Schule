// rot13 nimmt keinen Schlüssel.
// fehler: mm-informatik.rot13: die Verschiebung ist immer 13, `key` geht nicht
#import "@preview/mm-informatik:0.5.0": *
#rot13("Hallo", key: 3)
