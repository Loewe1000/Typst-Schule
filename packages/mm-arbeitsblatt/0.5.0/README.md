# mm-arbeitsblatt

Write worksheets with tasks, solutions, themes and variants.

Vorlage für Arbeitsblätter im Unterricht: Kopfzeile, Aufgaben mit Lösungen, Material und Punkten, Lücken, Kästen, neun Themes und mehrere Fassungen (Druck, Bildschirm, Lösung) aus einer Quelle.

Das Paket hängt von drei Schwesterpaketen ab und reicht deren Bausteine weiter: `mm-aufgaben` (`aufgabe`, `teilaufgabe`, `loesung`, `erwartung` …), `mm-raster` (`kariert`, `liniert`) und `mm-luecken` (`insert-a-word`, `iaword`). Fachbausteine (Mathematik, Physik, Informatik, Energie) werden nicht mehr mitgeliefert, siehe unten.

## Verwendung

```typ
#import "@preview/mm-arbeitsblatt:0.5.0": *

#show: arbeitsblatt.with(
  title: [Größen umrechnen],
  class: "MA-05",
  print: true,
  theme: "klar",
  points: "all",
  variants: ("print", "digital", "solutions"),
)

#memo[Wird die Einheit kleiner, multiplizierst du mit der Umrechnungszahl.]

#aufgabe(title: [Längen umrechnen], method: "pair")[
  + $4 "m" =$ #luecke[400] cm #erwartung(1)[400 cm] #loesung[400 cm]
  + $3 "km" =$ #luecke[3000] m #erwartung(1)[3000 m] #loesung[3000 m]
  #workspace[#kariert(4)]
]
```

Als Vorlage:

```
typst init @preview/mm-arbeitsblatt:0.5.0
```

Die Bausteine heißen deutsch (`arbeitsblatt`, `aufgabe`, `teilaufgabe`, `loesung`, `luecke`, `lsg`, `kariert` …), alles in den Klammern ist englisch. Ein gewöhnliches `typst compile` erzeugt ein Dokument; `typst compile --features bundle --format bundle ab.typ ausgabe/` erzeugt je Fassung eine Datei (`druck.pdf`, `digital.pdf`, `loesung.pdf`).

## Themes

`theme: auto` (Vorgabe) setzt die klassische Darstellung. Eingebaut sind `"klar"`, `"atlas"`, `"skizze"`, `"labor"`, `"kontur"`, `"leiste"`, `"riso"`, `"bauhaus"` und `"siegel"`; die Fachfarbe kommt aus dem Klassenkürzel (`"MA-05"` blau, `"PH-09"` orange …) oder aus `accent:`. `"siegel"` bleibt bei seinem Siegelrot, nur `accent:` ändert es; unter dem Titel steht dort der Titel in Caesar-Verschlüsselung.

![Die neun Themes im Vergleich](assets/themes.png)

Steht ein Titel mit Zahl davor (`[2. Übungsblatt]`), bleibt er Text. Im Blatt werden Aufzählungen (`+`, `1.`) zu Teilaufgaben, nicht aber in Kästen, Material und Kopfzeile; in Tabellenzellen gilt das nur für `+`.

## Schriften

Das Paket bringt keine Schriften mit. Jedes Theme nennt seine Wunschschrift und dahinter offene Ersatzschriften; ist nichts davon installiert, nimmt Typst eine eingebaute Schrift, und das Blatt bleibt lesbar (nur das Aussehen ändert sich). Typst meldet dann Warnungen der Art „unknown font family“; sie sind harmlos und verschwinden, sobald die Schriften installiert sind. Eigene Schriften setzt du mit `font:` und `math-font:`.

| Theme | Schrift (Ersatz) | Auszeichnungsschrift (Ersatz) |
|---|---|---|
| Vorgabe (ohne Theme) | Source Sans 3 (PT Sans, Fira Sans) | – |
| `klar` | Avenir Next (Nunito Sans, Lato) | – |
| `atlas` | Source Sans 3 (PT Sans) | – |
| `skizze` | SF Pro Rounded (Nunito, Fira Sans) | Playpen Sans (Fira Sans) |
| `labor` | Fira Sans (PT Sans) | Fira Code (DejaVu Sans Mono) |
| `kontur` | Helvetica Neue (Arimo, Fira Sans) | Futura (Jost, Fira Sans) |
| `leiste` | Lato (Fira Sans) | Montserrat (Fira Sans) |
| `riso` | PT Sans (Fira Sans) | Rockwell (Roboto Slab, Libertinus Serif) |
| `bauhaus` | Gill Sans (Cabin, Fira Sans) | Gill Sans, Ziffern in Futura (Jost) |
| `siegel` | Iowan Old Style (Libertinus Serif) | Big Caslon (EB Garamond, Libertinus Serif) |

Formeln setzt das Paket in Fira Math (`leiste`: Lato Math); ohne sie greift die eingebaute New Computer Modern Math. Offene Schriften gibt es bei Google Fonts (Fira, Lato, PT Sans, Nunito, Jost, Cabin, Arimo, Roboto Slab, EB Garamond, Montserrat, Playpen Sans).

## Fachbausteine: entfallene Namen

Frühere Versionen (als `arbeitsblatt`) reichten die Bausteine weiterer Pakete mit durch. Das tut `mm-arbeitsblatt` nicht mehr. Wer sie braucht, importiert sie selbst:

| Früher mitgeliefert | Jetzt importieren aus |
|---|---|
| `graphen`, `kreisdiagramm`, `steckbrief`, `geogebra-algebra`, `geogebra-cell` | `@preview/mm-mathe:0.5.0` |
| `berechnung`, `constants`, `datensatz`, `messdaten`, `messwerttabelle`, `schaltkreis`, `lineare-regression`, `quadratische-regression`, `polynom-regression`, `potenz-regression`, `exponentielle-regression`, `wurzel-regression` | `@preview/mm-physik:0.5.0` |
| `ascii-table`, `atbash`, `caesar`, `vigenere`, `rot13`, `bin-to-dec`, `dec-to-bin`, `dec-to-hex`, `hex-to-dec`, `frequency-analysis` (früher `haeufigkeitsanalyse`), `text-to-blocks` | `@preview/mm-informatik:0.5.0` |
| `energy-sketch` | `mm-energie` (noch nicht veröffentlicht) |

```typ
#import "@preview/mm-arbeitsblatt:0.5.0": *
#import "@preview/mm-physik:0.5.0": datensatz, messwerttabelle

#show: arbeitsblatt.with(title: [Messreihe], class: "PH-09", print: true)

#aufgabe(title: [Wertetabelle])[
  #messwerttabelle(datensatz((0, 1, 2, 3), name: "Zeit", unit: "s"))
]
```

Aus `mm-arbeitsblatt` kommen weiter `canvas`, `draw`, `plot`, `qty`, `num`, `unit`, `stickybox` und `fa-icon` (braucht die Schrift Font Awesome; die Symbole der Kästen kommen ohne sie aus); andere Fremdpakete (cetz, gentle-clues, codly …) importierst du selbst.

## Größen und Einheiten

`#qty[9.81][m/s^2]` und `#unit("km/h")` setzen den Bruch mit `per:` als Bruchstrich (`"fraction"`), Schrägstrich (`"symbol"`) oder Hochzahl (`"power"`). Was keine bekannte Einheit ist, steht als Text hinter der Zahl: `#qty("24", "Stück")`.

## Umstieg von älteren Versionen

Alte Parameter und Werte brechen mit einer Meldung ab, die den neuen Namen nennt (``mm-arbeitsblatt.arbeitsblatt: `loesungen` heißt jetzt `solutions` ``).

## Lizenz

MIT-0, siehe `LICENSE`.
