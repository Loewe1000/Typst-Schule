// mm-mathe 0.5.0: gegebene Zahlen stehen unverändert da, Koeffizienten sind
// kaufmännisch gerundet, Brüche exakt.
// erwartet: A ?𝑓\(1,999\) ?= ?−2,5
// erwartet: B?.*1,999.*−2,505
// erwartet: C .*1,999 ?𝑎 ?\+ ?𝑏 ?= ?−2,505
// erwartet: D ?𝑓\(𝑥\) ?= ?2,00 ⋅ 𝑥 ?\+ ?0,46
// erwartet: E ?𝑓\(𝑥\) ?= ?𝑎𝑥2 ?\+ ?𝑏𝑥 ?\+ ?𝑐
// nicht: 3333333
// nicht: 1\.999
#import "@preview/mm-mathe:0.5.0": steckbrief
#let a = steckbrief("f(1.999)=-2,505", "f(0)=1")
A #a.conditions.first()

B #a.condition-system

C #a.equations.first()

D #steckbrief("f(0)=0,457", "f(1)=2,454").math

E #steckbrief("f(0)=1", "f(1)=1", "f(2)=5").ansatz

#let d = steckbrief("f(0)=1/3", "f'(1)=2,5", "f(-1)=.5", "f(2)=5.", notation: "fraction")
#d.math #d.system #d.condition-system
// Bruchrechnung und Gleitkomma stimmen überein; Minuszeichen U+2212 erlaubt
#let gleich(a, b) = assert(calc.abs(a - b) < 1e-9 * calc.max(1, calc.abs(b)), message: repr((a, b)))
#gleich((d.function)(-1), 0.5)
#gleich((d.function)(2), 5)
#gleich((d.function)(0), 1 / 3)
#gleich((steckbrief("f(−1)=−2", "f(1)=4").function)(0), 1)
// Sehr kleine und sehr große Stellen: das System ist eindeutig lösbar
#let klein = steckbrief("f(0)=1", "f(0,001)=2", "f(0,002)=5", "f(0,003)=4")
#gleich((klein.function)(0.002), 5)
#let gross = steckbrief("f(1000)=1", "f(2000)=2", "f(3000)=5", "f'(1000)=0", "f'(3000)=0", tolerance: 1e-30)
#gleich((gross.function)(2000), 2)
// Bruch mit großen Zwischenwerten
#steckbrief("f(1,25)=0,125", "f(2,5)=1", "f(-3,75)=2", "f(4)=0", notation: "fraction").math
