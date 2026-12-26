# mm-mathe

Function graphs, curve-fitting tasks, equation steps, number lines, triangles, solids and nets, charts, tree diagrams, four-field tables and a GeoGebra-style algebra view for maths worksheets.

Werkzeuge für den Mathematikunterricht: Funktionsgraphen im Koordinatensystem mit Flächen, Punkten und Messreihen, Steckbriefaufgaben mit Gleichungssystem und Funktionsgleichung, Umformungen, Zahlenstrahl, Dreiecke, Körper und Netze, Diagramme, Vierfeldertafeln und die nachgebildete Algebra-Ansicht von GeoGebra.

Die Bausteine haben deutsche Namen, alles in den Klammern ist englisch.

| Bereich | Bausteine |
|---|---|
| Funktionen | `graphen`, `steckbrief` |
| Gleichungen und Zahlen | `umformung`, `zahlenstrahl` |
| Geometrie | `dreieck`, `rechter-winkel`, `winkelbogen`, `quader`, `netz`, `pyramide` |
| Daten und Zufall | `kreisdiagramm`, `saeulendiagramm`, `baumdiagramm`, `vierfeldertafel` |
| GeoGebra | `geogebra-algebra`, `geogebra-cell`, `geogebra-style` |

Säulendiagramme zeichnet das Paket `lilaq`, Baumdiagramme das Paket `tdtr`.

## Import

```typ
#import "@preview/mm-mathe:0.5.0": *
```

## Beispiel

```typ
#import "@preview/mm-mathe:0.5.0": *

#graphen(
  $x^2 - 2$,
  (term: $0,5 x + 1$, accent: red, labels: ((x: 2, body: $g$),)),
  domain: (x: (-3, 3), y: (-3, 5)),
  areas: ((between: ($x^2 - 2$, $0,5 x + 1$), domain: "intersections"),),
  marks: ((at: (0, -2), body: [$S$], position: "bottom-right"),),
)

#let sb = steckbrief("f(0)=2", "f'(0)=0", "f(2)=0", "f'(2)=0")
Ansatz #sb.ansatz, Ergebnis #sb.math

#umformung(($3x + 2 = 11$, $-2$), ($3x = 9$, $:3$), $x = 3$)

#dreieck(a: 3, b: 4, gamma: 90deg)

#kreisdiagramm((("Äpfel", 7), ("Birnen", 9), ("Kirschen", 4)), legend-position: "bottom")

#geogebra-algebra($v = vec(2, 1, 5)$, $P = (3, 1, -3)$)
```

![Parabel und Gerade im Koordinatensystem, die Fläche dazwischen ist gefüllt, der Scheitelpunkt S ist markiert](assets/bild-1.png)

![Steckbriefaufgabe mit Ansatz, Gleichungssystem und Ergebnis, daneben eine Gleichung mit Umformungsschritten](assets/bild-2.png)

![Rechtwinkliges Dreieck und Kreisdiagramm mit den Anteilen 35 %, 45 % und 20 %](assets/bild-3.png)

Weitere fertige Blätter liegen im Ordner `examples/` des Repositorys.

`kreisdiagramm` schreibt die Anteile in Prozent auf die Segmente, mit `percent: false` die Werte selbst.

Wo ein Term nicht definiert ist (`$sqrt(x)$` für negative `x`, `$1/x$` bei 0), bleibt der Graph leer. Eine eigene Funktion liefert dort `none`: `x => if x < 0 { none } else { calc.sqrt(x) }`.

## Messreihen

`graphen` zeichnet Messreihen (`datasets`) aus Zahlenarrays oder aus Datensätzen des Pakets `@preview/mm-physik:0.5.0` (Funktion `datensatz`). Vorsätze wie `prefix: "m"` werden dabei berücksichtigt. mm-mathe braucht dafür kein weiteres Paket.

## Abhängigkeiten

CeTZ, cetz-plot, zero, fancy-units und eqalc werden beim ersten Import automatisch geladen. `lilaq` (Säulendiagramme) und `tdtr` (Baumdiagramme) werden erst geladen, wenn `saeulendiagramm` oder `baumdiagramm` gebraucht wird.

## Schriften

Das Paket bringt keine Schriften mit. `geogebra-algebra` setzt „New Computer Modern Sans Math“, falls sie installiert ist; Typst liefert sie nicht mit. Fehlt sie, warnt Typst beim Kompilieren, und die mitgelieferte „New Computer Modern Math“ tritt an ihre Stelle.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
