# mm-raster

Squared and lined writing areas for worksheets and exams.

Karierte und linierte Schreibfelder für Arbeitsblätter, Klassenarbeiten und
Klausurbögen: mit fester Zeilenzahl, mit fester Höhe oder als flexible Felder,
die sich den freien Platz der Seite teilen.

## Installation

```typ
#import "@preview/mm-raster:0.5.0": kariert, liniert

#kariert(5)                          // fünf Zeilen Kästchen
#kariert(height: 3cm, columns: 12)   // feste Höhe, zwölf Kästchen breit
#liniert(3, line-height: 1.2cm)      // drei Schreibzeilen
```

## Flexible Felder

Mit einer Bruchzahl als Höhe teilen sich mehrere Felder den freien Platz der
Seite:

```typ
#import "@preview/mm-raster:0.5.0": kariert, liniert

#set page(height: 12cm)
Erste Aufgabe
#kariert(1fr)
Zweite Aufgabe
#liniert(2fr)
```

## Öffentliche Namen

`kariert`, `liniert`, `flex-area`, `is-flex-area`.
Die Bausteine heißen deutsch, alles in den Klammern ist englisch.
Das Paket nutzt intern CeTZ (`@preview/cetz`), das beim ersten Import
automatisch geladen wird. Eigene Schriften sind nicht nötig.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
