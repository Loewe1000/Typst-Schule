#import "@preview/mm-informatik:0.5.0": *

Geheimtext: #caesar("HALLO WELT", key: 3) \
Klartext: #caesar("KDOOR ZHOW", key: 3, inverse: true)

#caesar-table(key: 3)

#vigenere("HALLO WELT", key: "LEMON"), #rot13("Hallo"), #atbash("HALLO")

#dec-to-bin(42), #bin-to-dec("101010"), #dec-to-hex(255), #hex-to-dec("FF")

#ascii-table(domains: (("A", "E"),), fields: ("character", "dec", "hex", "bin"))

#text-to-blocks("HALLO WELT HEUTE", character-count: 5)

#let analysis = haeufigkeitsanalyse("Dies ist ein Beispieltext")
#analysis.chart
