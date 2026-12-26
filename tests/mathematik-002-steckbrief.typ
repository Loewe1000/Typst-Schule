// mathematik 0.0.2: gegebene Zahlen unverändert, Koeffizienten gerundet, Brüche exakt.
// erwartet: 𝑓 ?\(1,999\) = ?−2,505
// erwartet: 1,999a \+ b = ?−2,505
// erwartet: C ?𝑓\(𝑥\) ?= ?2,00 ⋅ 𝑥 ?\+ ?0,46
// nicht: 3333333
#import "@schule/mathematik:0.0.2": steckbrief
#let a = steckbrief("f(1.999)=-2.505", "f(0)=1")
A #a.bedingungen-system

B #a.gleichungssystem

C #steckbrief("f(0)=0.457", "f(1)=2.454").math

#let d = steckbrief("f(0)=1/3", "f'(1)=2.5", "f(-1)=.5", "f(2)=5.", notation: "frac")
#d.math #d.gleichungssystem #d.bedingungen-system
#let gleich(a, b) = assert(calc.abs(a - b) < 1e-9 * calc.max(1, calc.abs(b)), message: repr((a, b)))
#gleich((d.function)(-1), 0.5)
#gleich((d.function)(2), 5)
#gleich((d.function)(0), 1 / 3)
#let klein = steckbrief("f(0)=1", "f(0.001)=2", "f(0.002)=5", "f(0.003)=4")
#gleich((klein.function)(0.002), 5)
#steckbrief("f(1.25)=0.125", "f(2.5)=1", "f(-3.75)=2", "f(4)=0", notation: "frac").math
