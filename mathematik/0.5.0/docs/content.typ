#import "@schule/schuldocs:0.3.1": info, show-code, show-example, show-module, tip, warning
#import "../src/lib.typ" as mathematik

// Jedes Beispiel wird aus genau dem Quelltext gesetzt, der daneben steht:
// kompiliert das Handbuch, kompiliert auch jedes Beispiel.
#let scope = dictionary(mathematik)
#let example(source, width: 14cm) = show-example(
  rendered: eval(source.text, mode: "markup", scope: scope),
  source: source,
  width: width,
)

= Über dieses Paket

Das `mathematik`-Paket stellt Werkzeuge für den Mathematikunterricht bereit: Funktionsgraphen im Koordinatensystem, Steckbriefaufgaben, Umformungen, Zahlenstrahl, Dreiecke, Körper und Netze, Diagramme, Vierfeldertafeln und die nachgebildete Algebra-Ansicht von GeoGebra.

Die Bausteine tragen deutsche Namen (`graphen`, `dreieck`, `baumdiagramm`), alles in den Klammern ist englisch (`domain:`, `step:`, `areas:`).

Dieses Handbuch gliedert sich wie folgt:

+ *Schnellstart* -- erste Schritte
+ *Graphen* -- Funktionsgraphen, Beschriftungen, Flächen, Punkte
+ *Koordinatensystem* -- Achsen, Gitter, Größe
+ *Messreihen* -- Datenpunkte aus physik oder aus Zahlenreihen
+ *Steckbrief* -- Polynomfunktion aus Bedingungen
+ *Umformungen* -- Gleichungen Schritt für Schritt lösen
+ *Zahlenstrahl* -- Zahlen ablesen, eintragen, springen
+ *Dreiecke und Winkel* -- Planfiguren aus drei Stücken
+ *Körper und Netze* -- Quader, Pyramide, Würfelnetze
+ *Kreisdiagramm* -- Anteile darstellen
+ *Säulendiagramm* -- Häufigkeiten vergleichen
+ *Baumdiagramm* -- mehrstufige Zufallsversuche
+ *Vierfeldertafel* -- zwei Merkmale auszählen
+ *GeoGebra* -- die Algebra-Ansicht nachbilden
+ *Fehlermeldungen* -- was das Paket bei falschen Angaben meldet
+ *Umstieg auf 0.5.0* -- alte und neue Namen
+ *Referenz* -- alle Funktionen mit ihren Parametern

= Schnellstart

#show-code(```typ
#import "@schule/mathematik:0.5.0": *

#graphen($x^2 - 2$, $0,5 x + 1$, domain: (x: (-3, 3), y: (-3, 5)))

#let sb = steckbrief("f(0)=2", "f'(0)=0", "f(2)=0", "f'(2)=0")
Gesucht ist #sb.ansatz, gefunden: #sb.math

#umformung(($3x + 2 = 11$, $-2$), ($3x = 9$, $:3$), $x = 3$)

#dreieck(a: 3, b: 4, gamma: 90deg)

#kreisdiagramm((("Äpfel", 35), ("Birnen", 45), ("Kirschen", 20)))
```)

Wer `arbeitsblatt` oder `klassenarbeit` ab 0.5.0 benutzt, bekommt `graphen`, `steckbrief`, `kreisdiagramm`, `geogebra-algebra` und `geogebra-cell` von dort; alle anderen Bausteine brauchen eine eigene Importzeile: `#import "@schule/mathematik:0.5.0": dreieck, zahlenstrahl`.

Das Paket benutzt `cetz` 0.4.2, `cetz-plot` 0.1.3, `eqalc` 0.1.3, `fancy-units` 0.1.1, `zero` 0.5.0 und `@schule/physik:0.5.0`. Erst wenn ein Säulendiagramm oder ein Baumdiagramm gesetzt wird, kommen `lilaq` 0.7.0 und `tdtr` 0.6.1 dazu.

= Graphen

`graphen` zeichnet Funktionsgraphen in ein Koordinatensystem. Die Graphen sind die Positionsargumente, alles andere ist benannt.

== Terme und Funktionen

Ein Graph ist ein Term im Formelsatz oder eine Funktion. Terme dürfen so geschrieben werden wie an der Tafel: mit Dezimalkomma, ohne Malpunkt, mit Betragsstrichen.

#example(```typ
#graphen(
  $f(x) = 0,5 x^2 - 2$,
  $|x| - 1$,
  x => calc.sin(x),
  domain: (x: (-4, 4), y: (-3, 4)),
)
```)

Polstellen werden erkannt; dort entsteht keine senkrechte Verbindungslinie.

#example(```typ
#graphen($1/x$, domain: (-3, 3))
```)

== Graph mit Einstellungen

Für Farbe, Bereich, Strich und Beschriftung wird der Graph als Dictionary geschrieben.

#example(```typ
#graphen(
  (
    term: $x^2$,
    accent: blue,
    domain: (0, 3),
    labels: ((x: 2, body: $f(x) = x^2$, position: "bottom-right"),),
  ),
  (term: $-x + 6$, stroke: (thickness: 1pt, dash: "dashed"), accent: red),
  domain: (x: (-1, 4), y: (-1, 10)),
)
```)

Schlüssel eines Graphen:

- `term`: Term im Formelsatz oder Funktion (Pflicht)
- `domain`: Bereich `(von, bis)`, in dem der Graph gezeichnet wird; ohne Angabe der ganze x-Bereich
- `accent`: Farbe der Linie und Vorgabe für die Farbe der Beschriftung; ohne Angabe die Palettenfarbe nach Position
- `stroke`: Strich nur dieses Graphen; seine Farbe gilt, solange `accent` fehlt
- `labels`: Array aus Beschriftungen

Schlüssel einer Beschriftung in `labels`:

- `x`: Stelle auf der x-Achse, an der die Beschriftung am Graphen sitzt (Pflicht)
- `body`: Text (Pflicht)
- `position`: Lage zum Punkt: `"top-right"` (Vorgabe), `"top-left"`, `"bottom-right"`, `"bottom-left"`
- `distance`: Abstand vom Punkt, Vorgabe `1mm`
- `fill`: Hintergrund, Vorgabe `white`
- `text-fill`: Textfarbe, Vorgabe die Farbe des Graphen
- `font-size`: Schriftgröße, Vorgabe die des Dokuments
- `rotation`: Drehung, Vorgabe `0deg`

== Flächen

`areas` färbt Flächen: mit `term` die Fläche zwischen Graph und x-Achse, mit `between` die Fläche zwischen zwei Graphen.

#example(```typ
#graphen(
  x => calc.sin(x),
  domain: (x: (-1, 4), y: (-1.5, 1.5)),
  areas: (
    (term: x => calc.sin(x), domain: (0, calc.pi), fill: blue.transparentize(60%)),
  ),
)
```)

Mit `domain: "intersections"` reicht die Fläche von der kleinsten bis zur größten Schnittstelle im x-Bereich.

#example(```typ
#graphen(
  $x^2$,
  $x + 2$,
  domain: (x: (-3, 3), y: (-1, 6)),
  areas: ((between: ($x^2$, $x + 2$), domain: "intersections"),),
)
```)

Schlüssel einer Fläche: `term` oder `between` (genau eines), `domain` (`(von, bis)`, `"intersections"` oder ohne Angabe der x-Bereich) und `fill`. Der x-Bereich einer Fläche ist der in `domain` von `graphen` angegebene, sonst −5 bis 5; nach Messreihen richtet er sich nicht.

== Punkte

`marks` setzt Punkte, auf Wunsch mit Beschriftung.

#example(```typ
#graphen(
  $x^2 - 2$,
  domain: (x: (-3, 3), y: (-3, 4)),
  marks: (
    (at: (0, -2), body: [$S$], position: "bottom-right"),
    (at: (2, 2), body: [$P$], position: "top-left", symbol: "o", accent: red),
    (at: (-2, 2)),
  ),
)
```)

Schlüssel eines Punkts:

- `at`: der Punkt `(x, y)` (Pflicht)
- `body`: Beschriftung
- `position`: Lage der Beschriftung zum Punkt: `"top-right"` (Vorgabe), `"top-left"`, `"bottom-right"`, `"bottom-left"`, `"top"`, `"bottom"`, `"left"`, `"right"`
- `distance`: Abstand der Beschriftung, Vorgabe `2mm`
- `symbol`: Punktsymbol von CeTZ, Vorgabe `"x"`; auch `"o"`, `"square"`, `"triangle"` …
- `accent`: eine Farbe für den Rand und, wenn `fill` fehlt, die Füllung des Symbols
- `stroke`, `fill`: Rand und Füllung einzeln

== Eigene Zeichnungen

`annotations` nimmt Zeichenbefehle von CeTZ auf. Die Koordinaten sind die des Diagramms.

#example(```typ
#import "@preview/cetz:0.4.2": draw

#graphen(
  $0,5 x^2$,
  domain: (x: (-1, 4), y: (-1, 5)),
  annotations: {
    draw.line((2, 0), (2, 2), (0, 2), stroke: (dash: "dashed"))
    draw.circle((2, 2), radius: 0.1, fill: black)
  },
)
```)

= Koordinatensystem

== Achsenbereich

`domain` ist der Bereich beider Achsen oder je Achse ein eigener. Ohne Angabe reichen beide Achsen von −5 bis 5.

#example(```typ
#graphen($x$, domain: (-2, 2))
#graphen($x$, domain: (x: (0, 6), y: (-1, 3)))
```)

== Größe

Ohne Angabe ist eine Einheit auf jeder Achse 1 cm lang. `width` und `height` legen die Größe als Länge fest.

#example(```typ
#graphen($x^3 / 20$, domain: (x: (-5, 5), y: (-6, 6)), width: 8cm, height: 4cm)
```)

== Teilstriche und Gitter

`step` ist die Schrittweite der Teilstriche, `grid-lines` wählt die Gitterlinien. Beide gelten für beide Achsen oder je Achse einzeln.

#example(```typ
#graphen(
  x => calc.sin(x),
  domain: (x: (-6, 6), y: (-2, 2)),
  step: (x: (2, 1), y: 1),
  grid-lines: (x: "major", y: "all"),
  width: 10cm,
  height: 4cm,
)
```)

- `step: 2` -- Hauptschritt 2, Nebenschritt 1 (die Hälfte)
- `step: (2, 0.5)` -- Hauptschritt 2, Nebenschritt 0,5
- `step: none` -- keine Teilstriche
- `step: (x: 2)` -- nur die x-Achse; die andere Achse behält die Vorgabe
- `grid-lines: "all"` (Vorgabe), `"major"`, `"minor"` oder `none`

`graded-grid: true` setzt das Gitter in zwei Stärken: Die Linien der Hauptschritte sind kräftiger, die der Nebenschritte feiner. So lassen sich Werte leichter ablesen.

#example(```typ
#graphen(
  $0,5 x + 1$,
  domain: (x: (-2, 4), y: (-1, 4)),
  step: (1, 0.5),
  graded-grid: true,
)
```)

== Zahlen, die den Graphen ausweichen

Läuft ein Graph an den Achsen entlang, steht er oft auf den Zahlen. Mit `avoid-graphs: true` sucht sich jede Zahl einen freien Platz an ihrem Teilstrich: zuerst den gewohnten, dann die andere Seite der Achse, dann leicht verschoben. Sie weicht auch Punkten, Messpunkten und anderen Zahlen aus und steht auf weißem Grund.

#example(```typ
#let kurve = $x^2 - 2x - 3$
#let bereich = (x: (-3, 5), y: (-5, 6))
#grid(
  columns: 2,
  column-gutter: 1cm,
  graphen(kurve, domain: bereich, width: 5cm, height: 6cm),
  graphen(kurve, domain: bereich, width: 5cm, height: 6cm, avoid-graphs: true),
)
```)

Findet eine Zahl nirgends Platz, entfällt sie; mindestens drei Zahlen bleiben an jeder Achse stehen, wenn es so viele gibt. Zu große Zahlen werden etwas kleiner, damit Nachbarn sich nicht berühren. Ohne die beiden Angaben sieht jedes Koordinatensystem aus wie bisher.

== Achsenbeschriftung

`labels` ist das Paar `(x-Achse, y-Achse)`. Ein Eintrag `auto` behält die Vorgabe, `none` lässt die Beschriftung weg.

#example(```typ
#graphen(
  x => 2 * x,
  domain: (x: (0, 5), y: (0, 10)),
  labels: ([$t$ in s], [$s$ in m]),
  width: 6cm,
  height: 5cm,
)
```)

== Strich und Stützstellen

`stroke` ist der Strich aller Graphen; jeder Graph behält seine Palettenfarbe, solange der Strich keine Farbe nennt. `sample-count` ist die Zahl der Stützstellen je Graph.

#example(```typ
#graphen(
  x => calc.sin(5 * x),
  x => calc.cos(x),
  domain: (x: (-3, 3), y: (-2, 2)),
  stroke: 2.5pt,
  sample-count: 400,
)
```)

= Messreihen

`datasets` zeichnet Datenpunkte. Eine Messreihe ist ein Dictionary mit `x` und `y`; beide sind ein `datensatz` aus `@schule/physik:0.5.0` oder ein Array aus Zahlen. Achsenbereich, Teilstriche und Achsenbeschriftung richten sich dann nach den Daten, solange `domain`, `step` und `labels` nichts anderes sagen.

#example(```typ
#import "@schule/physik:0.5.0": datensatz

#let t = datensatz((0, 1, 2, 3, 4), name: $t$, unit: "s")
#let s = datensatz((0, 5, 20, 45, 80), name: $s$, unit: "m")

#graphen(x => 5 * x * x, datasets: ((x: t, y: s),), width: 10cm, height: 6cm)
```)

Mehrere Messreihen bekommen der Reihe nach die Palettenfarben. `symbol` wählt das Punktsymbol, `accent` die Farbe, `fill` und `stroke` Füllung und Rand einzeln.

#example(```typ
#graphen(
  datasets: (
    (x: (0, 1, 2, 3, 4), y: (0, 1, 4, 9, 16), symbol: "o"),
    (x: (0, 1, 2, 3, 4), y: (0, 2, 4, 6, 8), symbol: "square", accent: red, fill: white),
  ),
  width: 8cm,
  height: 6cm,
)
```)

Hat ein Datensatz einen Vorsatz (`prefix: "m"` bei `unit: "A"`), rechnet `graphen` die Werte in die Einheit der Achse um: 4 mA stehen bei 0,004 A. Alle Messreihen einer Achse müssen dieselbe Einheit haben.

= Steckbrief

`steckbrief` bestimmt eine Polynomfunktion aus Bedingungen. Der Grad ergibt sich aus der Zahl der Bedingungen (Grad = Anzahl − 1).

#example(```typ
#let sb = steckbrief("f(0)=2", "f'(0)=0", "f(2)=0", "f'(2)=0")

Ansatz: #sb.ansatz

Bedingungen und Gleichungssystem:
#sb.condition-system #h(1cm) #sb.system

Ergebnis: #sb.math

#graphen(sb.function, domain: (-1, 3))
```)

== Bedingungen

#show-code(```typ
"f(2)=3"      // Funktionswert
"f'(-1)=0"    // erste Ableitung
"f''(0)=6"    // zweite Ableitung
"f(1/2)=1"    // Brüche
"f(0)=0,5"    // Dezimalkomma oder Dezimalpunkt
```)

Legen die Bedingungen die Funktion nicht eindeutig fest, bricht `steckbrief` mit einer Meldung ab.

== Ergebnis

Das Ergebnis ist ein Dictionary:

- `ansatz`: allgemeine Funktionsgleichung
- `math`: Funktionsgleichung mit den berechneten Koeffizienten
- `math-digits`: Funktion, die `math` mit gewählter Stellenzahl liefert: `#(sb.math-digits)(4)`
- `function`: Funktion `x => f(x)`, zum Rechnen und für `graphen`
- `conditions`: die Bedingungen im Formelsatz (Array)
- `condition-system`: die Bedingungen untereinander
- `equations`: die Gleichungen des Gleichungssystems (Array)
- `system`: das Gleichungssystem untereinander
- `coefficients`: die Koeffizienten als Dictionary `(a: …, b: …, …)`, höchster Grad zuerst

Die Koeffizienten heißen der Reihe nach $a$, $b$, $c$, …; bei mehr als fünf Bedingungen heißt der sechste $f$ wie die Funktion.

== Zahlenformat

`notation` wählt die Schreibweise der Koeffizienten: `"decimal"` (Vorgabe), `"scientific"` oder `"fraction"` für exakte Brüche. `tolerance` ist der Betrag, unter dem ein Koeffizient als 0 gilt und wegfällt.

#example(```typ
#steckbrief("f(1/2)=3", "f'(-1)=1/2", "f''(0)=6", notation: "fraction").math

#steckbrief("f(100)=3", "f(200)=0.00015", notation: "scientific").math

#let sb = steckbrief("f(0)=1", "f(1)=1.5", "f(3)=0")
#(sb.math-digits)(4), #sb.coefficients.a
```)

= Umformungen

`umformung` setzt eine Gleichung und ihre Umformungen untereinander, am Gleichheitszeichen ausgerichtet. Jede Zeile ist eine Gleichung oder ein Paar aus Gleichung und Rechenschritt; der senkrechte Strich kommt von selbst.

#example(```typ
#umformung(
  ($3x + 2 = 11$, $-2$),
  ($3x = 9$, $:3$),
  $x = 3$,
)
```)

Ungleichungen und Brüche gehen genauso. Eine Zeile ohne Relationszeichen steht über die ganze Breite.

#example(```typ
#grid(
  columns: 2,
  column-gutter: 2cm,
  umformung(
    ($x/2 - 1/3 <= 4x$, $dot 6$),
    ($3x - 2 <= 24x$, $-3x$),
    ($-2 <= 21x$, $:21$),
    $-2/21 <= x$,
  ),
  umformung(
    ($2(x + 1) = 2x$, $-2x$),
    $2 = 0$,
    [keine Lösung],
    accent: red,
  ),
)
```)

- `accent`: Farbe der Rechenschritte
- `row-gutter`: Abstand der Zeilen

= Zahlenstrahl

`zahlenstrahl` zeichnet einen Zahlenstrahl; beginnt der Bereich unter 0, wird daraus eine Zahlengerade. `step` ist der Abstand der beschrifteten Striche oder das Paar `(Hauptschritt, Nebenschritt)`.

#example(```typ
#zahlenstrahl(
  domain: (0, 10),
  marks: ((at: 3, body: [A]), (at: 7.5, body: [B], accent: blue)),
)
```)

`blanks` setzt Kästchen zum Ausfüllen. Mit `(at: 70, body: lsg[70])` steht der Wert nur in der Lösung; `lsg` kommt aus `arbeitsblatt`.

#example(```typ
#zahlenstrahl(domain: (0, 100), step: (50, 10), blanks: (20, 70))
```)

`arrows` zeichnet Sprünge, zum Beispiel für das Rechnen mit negativen Zahlen.

#example(```typ
#zahlenstrahl(
  domain: (-5, 5),
  arrows: ((from: -2, to: 3, body: $+5$),),
)
```)

`numbers` bestimmt die Zahlen am Strahl: `none` lässt sie weg, ein Array nennt einzelne, eine Funktion macht aus dem Wert die Beschriftung, etwa einen Bruch.

#example(```typ
#zahlenstrahl(domain: (0, 2), step: (0.5, 0.25), numbers: n => $#(4 * n) / 4$, width: 9cm)

#zahlenstrahl(domain: (0, 1), step: 0.1, numbers: (0, 1), width: 9cm)
```)

= Dreiecke und Winkel

== Dreieck aus drei Stücken

`dreieck` rechnet aus drei Stücken das Dreieck aus. Seiten sind Zahlen (eine Einheit ist 1 cm lang, `unit` ändert das), Winkel tragen `deg`. Die Seite $c$ liegt unten, die Ecken stehen gegen den Uhrzeigersinn. Ein rechter Winkel wird erkannt und markiert.

#example(```typ
#dreieck(a: 3, b: 4, gamma: 90deg)
#h(1cm)
#dreieck(c: 4, alpha: 40deg, beta: 60deg, angles: auto)
```)

Welche Stücke zusammenpassen, prüft das Paket: Es meldet, wenn kein Dreieck entsteht oder wenn zwei verschiedene möglich sind.

== Beschriftung

`sides`, `angles` und `corners` beschriften Seiten, Winkel und Ecken. `auto` setzt die üblichen Namen, `none` keine. Bei `sides` und `angles` setzt ein Dictionary nur die genannten (`sides: (a: [3 cm])`); bei `corners` nennt eine Liste alle drei Ecken (`corners: ($P$, $Q$, $R$)`). Vorgabe sind die Namen der Ecken und Seiten.

#example(```typ
#dreieck(
  (0, 0), (4, 0), (1, 2.5),
  sides: (c: [4 cm], a: auto),
  angles: (alpha: [68°], beta: [40°]),
  altitudes: (c: $h_c$),
  fill: blue.lighten(85%),
)
```)

Statt der Stücke stehen hier drei Eckpunkte. `altitudes` zeichnet Höhen ein, genannt nach der Seite, auf der sie stehen: `("c",)` oder mit Namen `(c: $h_c$)`. Bei stumpfen Winkeln wird die Seite verlängert.

#example(```typ
#dreieck(a: 5, b: 2, c: 4, altitudes: ("b",), sides: (b: auto))
#h(1cm)
#dreieck(a: 3, c: 3.4, beta: 90deg, right-angle: "arc", rotation: 20deg)
```)

== Eigene Figuren

`rechter-winkel` und `winkelbogen` sind Zeichenbefehle für ein eigenes `cetz.canvas` (CeTZ 0.4.2). Beide nehmen drei Punkte, der Scheitel steht in der Mitte. Mit `canvas: false` gibt auch `dreieck` nur seine Zeichenbefehle zurück; dasselbe gilt für `quader`, `netz` und `pyramide`.

#example(```typ
#import "@preview/cetz:0.4.2"

#cetz.canvas({
  import cetz.draw: line, content
  dreieck((0, 0), (6, 0), (6, 3), canvas: false, sides: none, corners: ($A$, $B$, $C$))
  line((4, 0), (4, 2))
  rechter-winkel((0, 0), (4, 0), (4, 2))
  winkelbogen((6, 0), (0, 0), (6, 3), body: $alpha$, fill: yellow.lighten(60%))
  content((4, 2.35), $E$)
})
```)

= Körper und Netze

== Quader

`quader` nimmt Breite, Tiefe und Höhe. Das Schrägbild verkürzt Kanten nach hinten auf die Hälfte; verdeckte Kanten sind gestrichelt.

#example(```typ
#quader(3, 2, 1.5)
#h(1cm)
#quader(2, 2, 2, labels: (a: [2 cm]), fill: blue, corners: true)
#h(1cm)
#quader(3, 2, 2, labels: none, diagonals: ("face", "space"))
```)

== Netz

`netz` zeichnet mit drei Maßen das Netz eines Quaders. `faces` beschriftet die Flächen.

#example(```typ
#netz(3, 2, 1, unit: 7mm, fill: green)
#h(1cm)
#netz(2, 2, 2, unit: 5mm, labels: none, faces: ([1], [2], [3], [4], [5], [6]))
```)

Ein Array aus Zeilen setzt gleiche Quadrate, zum Beispiel für die Frage, ob ein Würfelnetz vorliegt: `1` ist ein Quadrat, `0` bleibt frei, Inhalt steht im Quadrat.

#example(```typ
#netz(((0, 1, 0, 0), (1, [A], 1, 1), (0, 1, 0, 0)), unit: 7mm)
#h(1cm)
#netz(((1, 1, 0, 0), (0, 1, 1, 0), (0, 0, 1, 1)), unit: 7mm)
```)

== Pyramide

`pyramide` nimmt Grundkante und Höhe, bei rechteckiger Grundfläche beide Grundkanten und die Höhe. Eingezeichnet wird, was in `labels` steht: die Höhe `h`, die Seitenhöhe `hs`, die halbe Diagonale `d` und die Seitenkante `s`.

#example(```typ
#pyramide(3, 3)
#h(1cm)
#pyramide(3, 3.2, labels: (a: [3 cm], h: auto, hs: $h_s$, s: $s$), fill: yellow)
#h(1cm)
#pyramide(3.5, 2, 3, labels: (a: auto, b: auto, h: auto, d: $e/2$), corners: true)
```)

= Kreisdiagramm

`kreisdiagramm` setzt ein Kreisdiagramm aus Paaren `(Beschriftung, Wert)`.

#example(```typ
#kreisdiagramm((("Äpfel", 35), ("Birnen", 45), ("Kirschen", 20)))
```)

`percent: true` (Vorgabe) setzt hinter jeden Wert ein Prozentzeichen; umgerechnet wird nichts, die Werte sollten sich also zu 100 ergänzen. Mit `percent: false` stehen die Werte ohne Zeichen da, mit `labeled: false` bleiben die Segmente leer.

#example(```typ
#kreisdiagramm(
  (("Ja", 12), ("Nein", 9), ("Enthaltung", 3)),
  percent: false,
  text-fill: white,
  legend-position: "bottom",
  accents: (green.darken(20%), red.darken(10%), gray),
  stroke: white + 1.5pt,
  width: 4cm,
)
```)

- `legend: false` -- keine Legende
- `legend-position` -- `"right"` (Vorgabe), `"left"`, `"top"`, `"bottom"`
- `accents` -- Farben der Segmente der Reihe nach
- `width` -- Durchmesser des Kreises

= Säulendiagramm

`saeulendiagramm` setzt Säulen aus Paaren `(Beschriftung, Wert)`. Gezeichnet wird mit dem Paket `lilaq`; die Schrittweite der Werteachse wählt das Paket, `step` legt sie fest.

#example(```typ
#saeulendiagramm(
  (("Hund", 10), ("Katze", 7), ("Fisch", none), ("Pferd", 3)),
  title: [Haustiere der 5b],
  labels: (none, [Anzahl]),
  step: (2, 1),
  labeled: true,
)
```)

Ein Wert `none` lässt den Platz frei, damit die Säule eingezeichnet werden kann. Sind alle Werte leer, reicht die Achse bis 10, mit eigenem `step` fünf Schritte weit; `max` legt ein anderes Ende fest. `labeled: true` schreibt den Wert über jede Säule, `step: (2, 1)` zeichnet zwischen den Hauptlinien feine Linien.

Mehrere Werte je Eintrag stehen nebeneinander, `legend` nennt ihre Namen. Mit `column-width: 100%` berühren sich die Säulen.

#example(```typ
#saeulendiagramm(
  (("Mo", (3, 5)), ("Di", (4, 1.5)), ("Mi", (2, 6))),
  legend: ([Klasse 5a], [Klasse 5b]),
  width: 6cm,
  height: 4cm,
)
```)

= Baumdiagramm

`baumdiagramm` macht aus einer Liste einen Baum. Jede Zeile nennt nach `/` die Wahrscheinlichkeit am Ast und nach dem Doppelpunkt den Knoten; was weiter eingerückt ist, hängt daran. Gezeichnet wird mit dem Paket `tdtr`.

#example(```typ
#baumdiagramm(path: ("G", "R"), levels: ([1. Zug], [2. Zug]))[
  / $1/4$: G
    / $1/3$: G
    / $2/3$: R
  / $3/4$: R
    / $1/2$: G
    / $1/2$: R
]
```)

`path` hebt einen Weg hervor: die Knoten der Reihe nach oder ihre Nummern von links. Ein Array aus Wegen hebt mehrere hervor. `levels` beschriftet die Stufen.

Ein Baum mit Anzahlen bekommt eine Wurzel mit `-`; `framed: true` setzt Kästen. Ein Ast ohne Beschriftung hat vor dem Doppelpunkt nichts stehen.

#example(```typ
#baumdiagramm(framed: true)[
  - 160
    / $1/4$: 40
      / : 10
      / : 30
    / $3/4$: 120
      / : 60
      / : 60
]
#h(1cm)
#baumdiagramm(direction: "right")[
  / $1/6$: 6
    / $1/6$: 6
    / $5/6$: keine 6
  / $5/6$: keine 6
    / $1/6$: 6
    / $5/6$: keine 6
]
```)

Lücken zum Ausfüllen sind Kästchen am Ast oder im Knoten. Was in `lsg` aus `arbeitsblatt` steht, erscheint nur in der Lösung:

#show-code(```typ
#let feld(wert) = box(
  width: 7mm, height: 9mm, stroke: 0.5pt + gray,
  align(center + horizon, lsg(wert)),
)

#baumdiagramm[
  / $1/4$: G
    / #feld($1/3$): G
    / #feld($2/3$): R
]
```)

Das ganze Blatt dazu liegt in `examples/arbeitsblatt.typ`.

= Vierfeldertafel

`vierfeldertafel` rechnet aus vier Zahlen die Summen selbst.

#example(```typ
#vierfeldertafel(
  (12, 8),
  (18, 62),
  row-labels: ([krank], [gesund]),
  column-labels: ([Test +], [Test −]),
  selected: ((1, 1),),
)
```)

Zum Ausfüllen bleiben Felder mit `none` leer; bekannte Summen stehen als dritter Eintrag der Zeile und als dritte Zeile. Passt eine angegebene Summe nicht zu den Feldern, meldet das Paket den Unterschied.

#example(```typ
#vierfeldertafel((0.12, none, 0.2), (none, none, none), (0.3, none, 1))
```)

- `total`: Name der Summen, Vorgabe `[gesamt]`; `none` lässt sie weg
- `selected`: hinterlegte Felder als `(Zeile, Spalte)`
- `column-width`, `height`: Größe der Felder

= GeoGebra

Drei Funktionen bilden die Algebra-Ansicht von GeoGebra nach, zum Beispiel für Aufgaben, in denen eine Eingabe gelesen oder ergänzt werden soll. Die Formeln brauchen die Schrift „New Computer Modern Sans Math“.

#example(```typ
#geogebra-algebra(
  $v = vec(2, 1, 5)$,
  $u = vec(1, -1, 3)$,
  $P = (3, 1, -3)$,
)
```)

`approximate-last: true` gibt der letzten Zelle die Schaltfläche „≈“, `columns` setzt mehrere Zellen nebeneinander.

#example(```typ
#geogebra-algebra($a = 3$, $b = 4$, $c = sqrt(a^2 + b^2)$, columns: 3, approximate-last: true)
```)

`geogebra-style` setzt nur die Formeln im GeoGebra-Stil, `geogebra-cell` eine einzelne Zelle ohne Rahmen.

#example(```typ
#geogebra-style[$g(t) = v + t u$]

#box(width: 5cm, stroke: 0.5pt + gray, inset: 0.8em, geogebra-cell(approximate: true)[$f(x) = x^2$])
```)

= Fehlermeldungen

Jede Funktion prüft ihre Angaben. Eine Meldung nennt Paket und Funktion, den Befund und die Abhilfe:

#show-code(```
mathematik.graphen: unbekannter Parameter `widht` – meintest du `width`?
mathematik.graphen: `samples` heißt jetzt `sample-count`
mathematik.graphen: `width` erwartet eine Länge oder `auto`, bekam `8` (int) – zum Beispiel `8cm`
mathematik.graphen: `marks: (1, 2)` ist ein nacktes Zahlenpaar – `marks: ((at: (1, 2)),)` schreiben
mathematik.steckbrief: `notation: "frac"` heißt jetzt `"fraction"`
mathematik.dreieck: aus den Seiten 1, 2, 5 entsteht kein Dreieck – zwei Seiten sind zusammen immer länger als die dritte
mathematik.vierfeldertafel: Zeile 1: 12 + 8 ergibt 20, angegeben ist 21
```)

= Umstieg auf 0.5.0 <umstieg>

Mit 0.5.0 haben alle Pakete einheitliche Namen: Die Bausteine bleiben deutsch, alles in den Klammern ist englisch. Alte Namen brechen beim Kompilieren mit einer Meldung ab, die den neuen Namen nennt. Wer die Namen nach den folgenden Tabellen umstellt, bekommt dasselbe Bild wie mit 0.0.2, bis auf die unter „Was sich sonst geändert hat“ genannten Fälle.

== Funktionen

#table(
  columns: (1fr, 1fr),
  stroke: 0.5pt + luma(180),
  table.header([*bisher (0.0.2)*], [*jetzt (0.5.0)*]),
  [`graphen`, `steckbrief`, `kreisdiagramm`], [unverändert, neue Parameter],
  [`geogebra-algebra`, `geogebra-cell`, `geogebra-style`], [unverändert, neue Parameter],
  [`teilaufgaben`, `tasks`], [`teilaufgaben` aus `@schule/aufgaben:0.5.0` (auch über `arbeitsblatt` und `klassenarbeit`); mathematik hat keine eigene Fassung mehr],
  [`geogebra-colors`, `geogebra-button`, `geogebra-approx-button`], [nur noch unter `internal`, ohne Zusicherung: `geogebra-palette`, `geogebra-menu-button`, `geogebra-approximate-button`],
  [`rand`, `randint`, `shuffle`, `m`, `a` … (aus random durchgereicht)], [entfallen; wer sie braucht, importiert `@schule/random:0.0.1`],
  [`umrechnungseinheit`], [entfällt],
)

== Parameter von `graphen`

#table(
  columns: (1fr, 1fr),
  stroke: 0.5pt + luma(180),
  table.header([*bisher*], [*jetzt*]),
  [`x: (0, 10)`], [`domain: (x: (0, 10))`],
  [`x: (0, 10), y: (-1, 3)`], [`domain: (x: (0, 10), y: (-1, 3))`],
  [`x: (-3, 3), y: (-3, 3)`], [`domain: (-3, 3)`],
  [`x: auto`, `y: auto`, `x: (-5, 5)`], [weglassen (`domain: auto`)],
  [`size: (10, 6)`], [`width: 10cm, height: 6cm`],
  [`size: 8`], [`width: 8cm, height: 8cm`],
  [`size: (10, 6), scale: 0.5`], [`width: 5cm, height: 3cm`],
  [`scale: 0.5` ohne `size`], [`width` und `height` ausrechnen: Achsenbereich mal 0,5 cm],
  [`step: 1`], [weglassen (`step: auto`)],
  [`x-step: 2`], [`step: (x: 2)`],
  [`x-step: (1, 0.5), y-step: 2`], [`step: (x: (1, 0.5), y: 2)`],
  [`x-label: [$t$]`], [`labels: ([$t$], auto)`],
  [`x-label: [$t$], y-label: [$s$]`], [`labels: ([$t$], [$s$])`],
  [`grid: "both"`], [weglassen (`grid-lines: "all"`)],
  [`grid: "major"`, `grid: "minor"`], [`grid-lines: "major"`, `grid-lines: "minor"`],
  [`grid: "none"`], [`grid-lines: none`],
  [`x-grid: "major"`], [`grid-lines: (x: "major")`],
  [`y-grid: "none"`], [`grid-lines: (y: none)`],
  [`line-width: 2pt`], [`stroke: 2pt`],
  [`samples: 400`], [`sample-count: 400`],
  [`fills: (…)`], [`areas: (…)`],
  [`fills: ($f$, $g$)`], [`areas: ((between: ($f$, $g$), domain: "intersections"),)`],
  [`fills: $f$`], [`areas: ((term: $f$, domain: "intersections"),)`],
  [`datensätze: (x: t, y: s)`], [`datasets: ((x: t, y: s),)`],
  [`datensätze: (xs, ys)`], [`datasets: ((x: xs, y: ys),)`],
  [`marks: ((1, 2),)`], [`marks: ((at: (1, 2)),)`],
  [`marks: (((1, 2), [P]),)`], [`marks: ((at: (1, 2), body: [P]),)`],
  [`annotations: {…}`], [unverändert],
  [weitere benannte Argumente (gingen an cetz-plot)], [entfallen, unbekannte Parameter sind ein Fehler],
)

== Schlüssel in `graphen`

#table(
  columns: (auto, 1fr, 1fr),
  stroke: 0.5pt + luma(180),
  table.header([*wo*], [*bisher*], [*jetzt*]),
  [Graph], [`color: red`, `clr: red`], [`accent: red`],
  [], [`color: 2` (Palettenindex)], [`accent: rgb("#D62728")`, siehe unten],
  [], [`label: (x: 1, content: $f$)`], [`labels: ((x: 1, body: $f$),)`],
  [Beschriftung eines Graphen], [`content`], [`body`],
  [], [`position: "tl"`, `"tr"`, `"bl"`, `"br"`], [`position: "top-left"`, `"top-right"`, `"bottom-left"`, `"bottom-right"`],
  [], [`size: 14pt`], [`font-size: 14pt`],
  [], [`color: black`], [`text-fill: black`],
  [], [`padding: 2mm`], [`distance: 2mm`],
  [], [`angle: 20deg`], [`rotation: 20deg`],
  [Fläche], [`color`, `clr`], [`fill`],
  [], [`domain: "auto"`, `auto-domain: true`], [`domain: "intersections"`],
  [Punkt], [`position: (1, 2)`, `pos: (1, 2)`], [`at: (1, 2)`],
  [], [`content: [P]`, `label: [P]`], [`body: [P]`],
  [], [`padding: 3mm`], [`distance: 3mm`],
  [], [`color`, `clr`], [`accent`],
  [], [`anchor: …`], [`position: …`, Werte siehe unten],
  [Messreihe], [`marker: "o"`], [`symbol: "o"`],
  [], [`marker: (symbol: "o", fill: white)`], [`symbol: "o", fill: white`],
  [], [`mark-style: (fill: white, stroke: red)`], [`fill: white, stroke: red`],
  [], [`color`, `clr`], [`accent`],
)

Der Palettenindex entfällt. Die Farben der Palette sind der Reihe nach `rgb("#1F77B4")`, `rgb("#D62728")`, `rgb("#2CA02C")`, `rgb("#FF7F0E")`, `rgb("#9467BD")`, `rgb("#8C564B")`, `rgb("#E377C2")`, `rgb("#7F7F7F")`, `rgb("#BCBD22")`, `rgb("#17BECF")`.

Die Lage der Beschriftung eines Punkts hieß `anchor`; `position` nennt jetzt, wo der Text vom Punkt aus steht. Ohne Angabe stand er bisher rechts unter dem Punkt, jetzt rechts darüber. Dasselbe Bild ergibt:

#table(
  columns: (1fr, 1fr),
  stroke: 0.5pt + luma(180),
  table.header([*bisher `anchor:`*], [*jetzt `position:`*]),
  [`"south-west"` (Vorgabe), `"br"`, `"bottom-right"`], [`"bottom-right"`],
  [`"south-east"`, `"bl"`, `"bottom-left"`], [`"bottom-left"`],
  [`"north-west"`, `"tr"`, `"top-right"`], [`"top-right"` (Vorgabe)],
  [`"north-east"`, `"tl"`, `"top-left"`], [`"top-left"`],
  [`"south"`, `"b"`, `"bottom"`], [`"bottom"`],
  [`"north"`, `"t"`, `"top"`], [`"top"`],
  [`"west"`, `"r"`, `"right"`], [`"right"`],
  [`"east"`, `"l"`, `"left"`], [`"left"`],
)

== `steckbrief`

#table(
  columns: (1fr, 1fr),
  stroke: 0.5pt + luma(180),
  table.header([*bisher*], [*jetzt*]),
  [`notation: "dec"`, `"sci"`, `"frac"`], [`notation: "decimal"`, `"scientific"`, `"fraction"`],
  [`precision: 1e-10`], [`tolerance: 1e-10`],
  [`sb.gleichungssystem`], [`sb.system`],
  [`sb.gleichungssystem-raw`], [`sb.equations`],
  [`sb.bedingungen`], [`sb.conditions`],
  [`sb.bedingungen-system`], [`sb.condition-system`],
  [`sb.a`, `sb.b`, `sb.c` …], [`sb.coefficients.a`, `sb.coefficients.b`, `sb.coefficients.c` …],
  [`sb.bedingungen-raw`, `sb.bedingungen-system-raw`], [entfallen],
  [`sb.error`, `sb.grad` (wenn es keine eindeutige Lösung gibt)], [entfallen; die Funktion bricht mit einer Meldung ab],
  [`sb.ansatz`, `sb.math`, `sb.math-digits`, `sb.function`], [unverändert],
)

== `kreisdiagramm`

#table(
  columns: (1fr, 1fr),
  stroke: 0.5pt + luma(180),
  table.header([*bisher*], [*jetzt*]),
  [`legend: "r"`, `legend: true`, `legend: none`], [weglassen],
  [`legend: "l"`, `"t"`, `"b"`], [`legend-position: "left"`, `"top"`, `"bottom"`],
  [`legend: false`], [unverändert],
  [`legend: (…)` (Dictionary für cetz-plot)], [entfällt],
  [`show-percentage: false`], [`labeled: false`],
  [`mode: "absolute"`], [`percent: false`],
  [`mode: "percent"`], [weglassen (`percent: true`)],
  [`label-color: white`], [`text-fill: white`],
  [`colors: (…)`, `slice-style: (…)`], [`accents: (…)`],
  [`radius: 3.5`], [`width: 7cm` (Durchmesser als Länge)],
  [`stroke: …`], [unverändert],
  [`gap`, `value-key`, `label-key`, `inner-label`, `outer-label`], [entfallen],
)

== GeoGebra

#table(
  columns: (1fr, 1fr),
  stroke: 0.5pt + luma(180),
  table.header([*bisher*], [*jetzt*]),
  [`geogebra-cell($…$, approx: true)`], [`geogebra-cell($…$, approximate: true)` oder `geogebra-cell(approximate: true)[$…$]`],
  [`geogebra-algebra(…, last-has-approx: true)`], [`geogebra-algebra(…, approximate-last: true)`],
)

== Was sich sonst geändert hat

- Eine ausdrücklich geschriebene Vorgabe gilt jetzt auch zusammen mit Messreihen. Bisher wurden `x: (-5, 5)`, `y: (-5, 5)`, `step: 1`, `x-label: [$x$]` und `y-label: [$y$]` neben `datensätze` als „nicht gesetzt“ behandelt; wer das alte Bild will, lässt diese Angaben weg.
- `domain` ohne Angabe ist immer `(-5, 5)` oder der Bereich der Messreihen. Das frühere `x: auto` ohne Messreihen (der Bereich ergab sich aus den Stützstellen) gibt es nicht mehr.
- Mit `scale` wuchsen auch Symbole und Abstände der Achsenbeschriftung; mit `width` und `height` ändert sich nur die Größe des Koordinatensystems.
- Ein Graph, eine Fläche oder ein Punkt in einer Form, die das Paket nicht kennt, ist ein Fehler. Bisher wurde manches still übergangen: ein Graph ohne `term`, `marks: (1, 2)`, ein `label` falschen Typs.
- `stroke` und `accent` dürfen im selben Graphen stehen; bisher brach das bei `stroke: red + 2pt` ab. Wie bisher `color` gewinnt `accent` gegen eine Farbe, die in `stroke` steht.
- Hat ein Datensatz aus physik einen Vorsatz (`prefix: "m"`), werden seine Werte in die Einheit der Achse umgerechnet: 40 mA stehen bei 0,04 A. Bisher standen sie unverändert an der Achse (40 bei „in A“). Wer die alten Zahlen an der Achse will, schreibt den Vorsatz in die Einheit (`unit: "mA"`) und lässt `prefix` weg.
- Leere Zellen einer Messreihe (`none`, Zellen aus `messdaten`) werden übersprungen.
- `steckbrief` nimmt das Dezimalkomma an (`"f(0)=0,5"`), rechnet mit mehr als acht Bedingungen und benutzt `tolerance` auch beim Lösen des Gleichungssystems.
- `kreisdiagramm(legend: false)` setzt das Diagramm ohne Legende; bisher brach der Aufruf ab.
- Ein Punkt in `marks` mit einem Rand wie `stroke: blue + 2pt` und ohne `fill` wird in der Farbe des Rands gefüllt; bisher brach der Aufruf ab.

= Referenz

== Graphen
#show-module(read("../src/graphs.typ"), name: "graphs", scope: scope)

== Steckbrief
#show-module(read("../src/polynomial.typ"), name: "polynomial", scope: scope)

== Umformungen
#show-module(read("../src/algebra.typ"), name: "algebra", scope: scope)

== Zahlenstrahl
#show-module(read("../src/number-line.typ"), name: "number-line", scope: scope)

== Dreiecke und Winkel
#show-module(read("../src/geometry.typ"), name: "geometry", scope: scope)

== Körper und Netze
#show-module(read("../src/solids.typ"), name: "solids", scope: scope)

== Kreisdiagramm
#show-module(read("../src/charts.typ"), name: "charts", scope: scope)

== Säulendiagramm, Baumdiagramm und Vierfeldertafel
#show-module(read("../src/statistics.typ"), name: "statistics", scope: scope)

== GeoGebra
#show-module(read("../src/geogebra.typ"), name: "geogebra", scope: scope)
