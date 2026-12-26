# mm-informatik

*Classic ciphers, frequency analysis and number systems for computer science lessons.*

Werkzeuge für den Informatikunterricht in Typst: klassische Chiffren (Caesar,
Vigenère, Atbash, ROT13) mit Schlüsseltabelle, Häufigkeitsanalyse mit
Säulendiagramm, Umwandlungen zwischen Binär-, Dezimal- und Hexadezimalzahlen,
ASCII-Tabelle und Textblöcke.

## Import

```typ
#import "@preview/mm-informatik:0.5.0": *
```

## Beispiel

```typ
#import "@preview/mm-informatik:0.5.0": *

Geheimtext: #caesar("HALLO WELT", key: 3) \
Klartext: #caesar("KDOOR ZHOW", key: 3, inverse: true)

#caesar-table(key: 3)

#vigenere("HALLO WELT", key: "LEMON"), #rot13("Hallo"), #atbash("HALLO")

#dec-to-bin(42), #bin-to-dec("101010"), #dec-to-hex(255), #hex-to-dec("FF")

#ascii-table(domains: (("A", "E"),), fields: ("character", "dec", "hex", "bin"))

#text-to-blocks("HALLO WELT HEUTE", character-count: 5)

#let analysis = frequency-analysis("Dies ist ein Beispieltext")
#analysis.chart
```

## Funktionen

| Funktion | Zweck |
|---|---|
| `caesar(text, key:, inverse:)` | Caesar-Chiffre; `key` ist Verschiebung (Zahl) oder Schlüsselwort (Text) |
| `caesar-table(key:)` | Schlüsseltabelle der Caesar-Chiffre |
| `vigenere(text, key:, inverse:)` | Vigenère-Chiffre mit Schlüsselwort |
| `atbash(text)`, `rot13(text)` | selbstinverse Chiffren |
| `frequency-analysis(text)` | Buchstaben zählen; Ergebnis mit `counts`, `frequencies`, `items`, `chart`, `text` |
| `bin-to-dec`, `dec-to-bin`, `hex-to-dec`, `dec-to-hex` | Zahlensysteme, Zahlen ab 0, ohne führende Nullen; `dec-to-bin` und `dec-to-hex` liefern Text |
| `ascii-table(domains:, rows:, fields:, colored:)` | ASCII-Tabelle, Zeichen 0 bis 127 |
| `text-to-blocks(text, character-count:)` | Text in Blöcken fester Länge; nur A–Z und a–z bleiben, Umlaute und ß entfallen (vorher als `AE`, `SS` schreiben) |

## Schriften

Das Paket bringt keine Schriften mit. Die ASCII-Tabelle setzt ihre Zellen in
einer Festbreitschrift: „DejaVu Sans Mono“ (in Typst eingebaut), sonst
„Liberation Mono“. Es ist keine zusätzliche Schrift nötig.

## Abhängigkeiten

`@preview/cetz` und `@preview/cetz-plot` (für das Säulendiagramm).

## Lizenz

MIT, siehe `LICENSE`.
