# mm-raster

_Draw squared and lined writing areas for worksheets._

Mit mm-raster setzt du karierte und linierte Schreibfelder in deine
Arbeitsblätter, Klassenarbeiten und Klausurbögen: für Rechnungen, Skizzen,
Begründungen oder Kopfzeilen wie Name und Datum. Du gibst die Zeilenzahl oder
die Höhe an, und das Feld passt sich der Seitenbreite an. Felder können sich
auch den freien Platz der Seite teilen, sodass jede Aufgabe genau so viel Raum
bekommt, wie noch übrig ist.

![Ein kariertes Feld mit vier Zeilen unter der Aufforderung "Rechne und schreibe auf" und ein liniertes Feld mit drei Zeilen unter "Begründe in ganzen Sätzen"](assets/bild-1.png)

## Schnellstart

```typ
#import "@preview/mm-raster:0.5.0": kariert, liniert

Rechne und schreibe auf:
#kariert(4)
Begründe in ganzen Sätzen:
#liniert(3)
```

Die Zahl vorn ist die Zeilenzahl. Ohne Angabe entsteht ein Feld mit einer Zeile.

## Weitere Beispiele

### Feste Höhe und Breite

Mit `height` legst du die Höhe fest, mit `columns` die Breite in Kästchen. Die
Größe eines Kästchens stellst du mit `grid-size` ein.

```typ
#import "@preview/mm-raster:0.5.0": kariert

#kariert(height: 2cm, columns: 12)
#kariert(3, columns: 8, grid-size: 0.7cm)
```

![Zwei karierte Felder: oben vier Zeilen mit zwölf Kästchen Breite, darunter drei Zeilen mit acht größeren Kästchen](assets/bild-2.png)

### Linierte Felder mit Beschriftung

Mit `items` stehen Beschriftungen wie "Name:" direkt auf den Linien. Die
Zeilenzahl ergibt sich dann aus der Zahl der Beschriftungen.

```typ
#import "@preview/mm-raster:0.5.0": liniert

#liniert(
  items: ([Name:], [Datum:], [Klasse:]),
)
Notizen:
#liniert(2, line-height: 1.2cm)
```

![Drei Linien mit den Beschriftungen Name, Datum und Klasse und darunter zwei weitere Linien unter "Notizen"](assets/bild-3.png)

### Felder, die sich den freien Platz teilen

Mit einem Anteil wie `1fr` oder `2fr` als Höhe teilen sich mehrere Felder den
Platz, der auf der Seite übrig bleibt. Hier bekommt die zweite Aufgabe doppelt
so viel Platz wie die erste.

```typ
#import "@preview/mm-raster:0.5.0": kariert, liniert

#set page(height: 12cm)
Erste Aufgabe
#kariert(1fr)
Zweite Aufgabe
#liniert(2fr)
```

![Eine Seite mit zwei Aufgaben: ein kariertes Feld für die erste und ein doppelt so hohes liniertes Feld für die zweite Aufgabe](assets/bild-4.png)

### Text und Zeichnungen im Raster

Mit `overlay` steht eine Aufgabenstellung oben links im Raster. Mit
`annotations` zeichnest du zusätzlich Linien oder Beschriftungen hinein, etwa
für Musterlösungen. Die Einheit ist dabei ein Kästchen. Gezeichnet wird mit
CeTZ (`@preview/cetz`), das beim ersten Import automatisch geladen wird.

```typ
#import "@preview/mm-raster:0.5.0": kariert
#import "@preview/cetz:0.4.2": draw

#kariert(
  5,
  columns: 16,
  overlay: [Verbinde A und B.],
  annotations: {
    draw.line((2, 1), (10, 3), stroke: black)
    draw.content((2, 1), [A], anchor: "north-east", padding: 0.1)
    draw.content((10, 3), [B], anchor: "south-west", padding: 0.1)
  },
)
```

![Ein kariertes Feld mit der Aufgabe "Verbinde A und B" und einer eingezeichneten Strecke zwischen den Punkten A und B](assets/bild-5.png)

## Funktionen und Optionen

| Funktion | Zweck |
| --- | --- |
| `kariert(zeilen, ..)` | Kariertes Feld; Zeilenzahl vorn, ohne Angabe eine Zeile |
| `liniert(zeilen, ..)` | Liniertes Feld; Zeilenzahl vorn, ohne Angabe eine Zeile |
| `flex-area(höhe, zeichnen)` | Eigenes flexibles Feld: `höhe` ist ein Anteil wie `1fr`, `zeichnen` bekommt die tatsächliche Höhe und gibt den Inhalt zurück |
| `is-flex-area(inhalt)` | Prüft, ob etwas ein flexibles Feld ist (`true` oder `false`) |

Die wichtigsten Optionen von `kariert`:

| Option | Bedeutung | Vorgabe |
| --- | --- | --- |
| `columns` | Breite in Kästchen (nicht zusammen mit `width`) | verfügbare Breite |
| `width` | Breite als Länge (nicht zusammen mit `columns`) | verfügbare Breite |
| `height` | feste Höhe statt der Zeilenzahl | aus der Zeilenzahl |
| `grid-size` | Kantenlänge eines Kästchens | `0.5cm` |
| `items`, `item-rows` | Beschriftungen im Raster und Kästchen je Beschriftung | keine, `2` |
| `overlay` | Inhalt oben links über dem Raster | keiner |
| `annotations` | CeTZ-Zeichnung über dem Raster | keine |
| `stroke` | Stil der Gitterlinien | helles Grau |
| `fill` | Hintergrund des Felds | weiß |

Die wichtigsten Optionen von `liniert`:

| Option | Bedeutung | Vorgabe |
| --- | --- | --- |
| `width` | Breite des Felds | verfügbare Breite |
| `line-height` | Höhe einer Zeile | `1cm` |
| `items`, `item-rows` | Beschriftungen auf den Linien und Zeilen je Beschriftung | keine, `1` |
| `stroke` | Stil der Linien | helles Grau |

Bei falschen Angaben, zum Beispiel einer Zeilenzahl zusammen mit `height`,
bricht das Paket mit einer verständlichen Meldung ab.

## Schriften

Das Paket bringt keine Schriften mit. Beschriftungen und Aufgabentexte nutzen
die Schrift deines Dokuments, die Bilder oben zeigen die Typst-Standardschrift.
Wenn du in deinem Dokument eine Schrift einstellst, die auf dem Rechner fehlt,
meldet Typst "unknown font family" und nimmt eine Ersatzschrift. Das ist nur
eine Warnung und ändert nichts an den Rastern.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
