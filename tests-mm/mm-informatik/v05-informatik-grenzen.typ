// Größte Zahlen, führende Nullen, Steuerzeichen, Häufigkeiten.
// erwartet: G1 9223372036854775807 9223372036854775807 5 10
// erwartet: G2 7FFFFFFFFFFFFFFF 1111
// erwartet: NUL
// erwartet: DEL
// erwartet: H 1 2 40
#import "@preview/mm-informatik:0.5.0": *

#let max = 9223372036854775807
G1 #hex-to-dec("7FFFFFFFFFFFFFFF") #bin-to-dec("0" * 10 + "1" * 63) #bin-to-dec("0101") #hex-to-dec("000000000000000000A")

G2 #dec-to-hex(str(max)) #dec-to-bin("000000000000000000000000015")

#ascii-table(domains: ("\u{0}", " ", "\u{7f}"), rows: 3)

#let a = frequency-analysis("Hallo äß 1")
H #a.counts.H #a.counts.L #calc.round(a.frequencies.L)
#a.chart
