# Plan: der Namensraum `@schule` ins Typst-Universum (`@preview`)

Stand: 25.12.2026. Das ist ein reiner Plan. Es wurde nichts an den Paketen geändert, nichts committet, gepusht oder eingereicht, und es gibt keine neuen GitHub-Repos oder Pull Requests.

Quellen der Richtlinien (am 25.12.2026 aus `typst/packages`, Zweig `main`, gelesen): `docs/README.md` (Einreichung), `docs/manifest.md` (Manifest, Namensregeln, Vorlagen), `docs/files.md` (Größen), `docs/licensing.md`, `docs/resources.md` (Bilder, Schriften), `docs/documentation.md`, `docs/typst.md`, `docs/tips.md`, `docs/CATEGORIES.md`, `docs/DISCIPLINES.md`. Namensprüfung gegen `https://packages.typst.org/preview/index.json` (5525 Einträge, 1861 Namen, Stand Abruf heute) und gegen Pull Requests in `typst/packages` per `gh search`.

## Entschieden am 25.12.2026 (Antworten des Nutzers auf Abschnitt 8)

Diese Festlegungen gelten und gehen dem Rest des Textes vor, wo er abweicht.

| # | Entscheidung |
|---|---|
| 1 | Namensschema **A: `mm-`**. |
| 2 | Lukas Köhl wurde gefragt und ist einverstanden: bleibt als Autor in den Manifesten (F8 erledigt, Wortlaut im PR-Text festhalten). |
| 3 | `angela` und `gutachten` bleiben privat. |
| 4 | Startversion **0.5.0** (gleich der heutigen Linie). Die Zuordnung in 4.2 ist dann 1:1 in der Nummer. |
| 5 | **Monorepo.** |
| 6 | Lizenz: `MIT`, bei `arbeitsblatt`, `klassenarbeit`, `flashcards` `MIT-0`. |
| 7 | **`abbozza` (`mm-hathi`) komplett zurückgestellt**, auch nicht in Welle 3. |
| 10 | **`operatoren` (`mm-operatoren`) vorerst nicht einreichen** (26.12.2026): Texte stammen aus der niedersächsischen Operatorenliste, Lizenz ungeklärt; italienische Fassung entfernt. Paket bleibt lokal gebaut; Einreichung erst nach Klärung (eigene Definitionen oder Erlaubnis). |
| 11 | **`flashcards` (`mm-lernkarten`) wird nicht veröffentlicht** (26.12.2026): Der Code stammt fast wörtlich von `cartao` (Gavin Vales, MIT), das schon im Universe liegt. Paket und Tests entfernt; die Einträge weiter unten sind damit überholt. |
| 8 | `blockst`, `typstage`, `brainroot` bleiben außerhalb der Familie. |
| 9 | Der lokale Stand soll auf `main` zusammengeführt werden (Vorgehen offen, siehe Antwort im Chat). |

---

## 0. Entscheidungsvorlage (eine Seite)

**Lage in drei Sätzen.** Von 25 lokalen Ordnern sind 17 echte Fachpakete, 4 sind Altlasten (`messwerttabellen`, `options`, `random`, `typopst`), 3 sind schul- oder projektgebunden (`angela`, `gutachten`, `eduki`), eins ist ein Werkzeug (`schuldocs`). `blockst` und `typstage` stehen schon im Universum (`blockst` bis 0.4.3, `typstage` bis 0.3.0, der PR `typstage:0.6.0` ist offen). Die Kopplung ist klein: `arbeitsblatt` zieht acht weitere Pakete hinein, `klassenarbeit` drei, sonst gibt es nur vier Einzelkanten. Private Daten gibt es kaum: keine Zugangsdaten, keine echten Schülerdaten, ein Schullogo, ein Schulname samt Adresse (nur in `angela`) und Schriften, die das Universum nicht mitliefert.

**Meine Empfehlung.**

| Frage | Empfehlung |
|---|---|
| Namensschema | **A: Präfix `mm-`** (Mathemenschen): `mm-aufgaben`, `mm-arbeitsblatt` usw. Alle 18 Namen sind frei (Abschnitt 1). Die Namen sind kurz, passen zu `@mathemenschen` und stehen in der Universe-Liste nebeneinander. Rückfall: `lehr-`. |
| Umfang | Zuerst 4 Pakete (Welle 1), dann 6 (Welle 2), der Rest später. Nie veröffentlichen: `angela`, `eduki`, `options`, `typopst`, `messwerttabellen`, `random` als eigenes Paket, `schuldocs`. `gutachten` nur später und nur neu gebaut ohne Schul- und Landesbezug (Abschnitt 3). |
| Kopplung | Die Pakete bleiben getrennt und dürfen von anderen Universumspaketen abhängen, solange diese vorher veröffentlicht sind. Echte Entkopplung nur an vier Stellen (Abschnitt 2.2): `random` einkopieren, `mathematik`→`physik` lösen, `insert-a-word`→`aufgaben` lösen, Schullogo und Schulfarben aus `klassenarbeit`/`klausurboegen` entfernen. `arbeitsblatt` bekommt schlanke Pflichtabhängigkeiten und bindet die Fachbausteine nur noch als Zusatz ein. |
| Version | Neu bei **0.5.0** (entschieden) unter dem neuen Namen. Eine Zuordnungstabelle hält fest, welche `@schule`-Version daraus wurde. Die alten `@schule`-Versionen bleiben unverändert. |
| Repo | **Ein Monorepo** (heutiges `Typst-Schule`, sauber umgebaut) mit Skript `release.sh <paket>`, das ein Paket kopiert (keine Submodule) und den Einreich-Ordner für einen Fork von `typst/packages` füllt. |
| Lizenz | `MIT` für Bibliotheken, `MIT-0` für die drei Pakete mit Vorlage (`arbeitsblatt`, `klassenarbeit`, `flashcards`). Je Paket eine Datei `LICENSE` (heute **fehlt sie in allen Paketen außer `blockst` und `typstage`**). |
| Autoren | `Alexander Schulz <@Loewe1000>`. Lukas Köhl steht heute in 8 Manifesten (`arbeitsblatt`, `aufgaben`, `klassenarbeit`, `klausurboegen`, `patterns`, `schuldocs`, dazu Docs von `informatik`, `mathematik`, `physik`). Er muss vorher zustimmen. |
| Schriften | Das Universum erlaubt keine Schriften in Paketen. Jedes Paket braucht Rückfälle auf mit Typst ausgelieferte oder freie Schriften und eine README-Zeile zu empfohlenen Schriften. `Myriad Pro`, `Lucida Grande`, `Arial`, `Calibri`, `Helvetica Neue`, `SF Pro`, `Avenir Next`, `Futura`, `Gill Sans` sind nicht frei verfügbar. |

**Entscheidungen, die du treffen musst** (nummeriert, damit du kurz antworten kannst):

1. Namensschema A (`mm-`), B (`lehr-`) oder C (`kreide-`)?
2. Lukas Köhl: fragen und als Autor führen, oder seine Anteile ersetzen?
3. `gutachten` und `angela`: endgültig privat? (Meine Annahme: ja.)
4. Startversion 0.1.0 oder 0.5.0? (entschieden: 0.5.0)
5. Monorepo (empfohlen) oder ein Repo pro Paket?
6. Lizenz: `MIT` und `MIT-0` wie vorgeschlagen?
7. `abbozza`/Hathi: ist die Verwendung der Abbozza-Kacheln (SVG-Bilder) lizenzrechtlich geklärt? (Abschnitt 3)
8. `blockst`, `typstage`, `brainroot`: bleiben sie außerhalb der Familie? (Meine Annahme: ja, sie haben eigene Namen und eigene Repos.)

**Annahmen, die ich getroffen habe** (korrigiere mich): Quelle der Wahrheit ist der lokale Ordner (Abschnitt 1.1). Die fertigen 0.5.0-Versionen sind die Ausgangsbasis. Dokumente, die heute `@schule/...:x.y.z` importieren, sollen weiter laufen.

---

## 1. Bestandsaufnahme

### 1.1 Quelle der Wahrheit

| Ort | Befund |
|---|---|
| `~/Library/Application Support/typst/packages/schule/` | **Maßgeblich.** Das ist selbst ein Git-Klon von `Loewe1000/Typst-Schule`, Zweig `trimino-0.5.0`, mit **34 uncommitteten Änderungen** (u. a. `arbeitsblatt/0.5.0/src/themes.typ`, `worksheet.typ`, `template/ab.typ`, `typlace/0.0.2/*`, `tools/cutter/*`). Hier liegen die Versionen 0.5.0 aller Fachpakete, `typstage` bis 0.6.0 und der Ordner `plan-0.4/` mit alten Inventaren (535 KB Markdown, teils überholt). |
| `/Users/alexander/Documents/GitHub/Typst-Schule` | **Hinkt hinterher.** Zweig `arbeitsblatt-0.3.1`: `arbeitsblatt` nur bis 0.3.1, `aufgaben` bis 0.3.0, `klassenarbeit` bis 0.3.0, die Fachpakete nur 0.0.x, kein `trimino`, kein `typstage`, kein 0.5.0. Es hat die Struktur mit `.github/` (Docs-Build, Versionsprüfung). |
| `Typst-Schule-siegel` | Git-Worktree desselben Repos, Zweig `theme-siegel`. Kein eigenes Paket. |
| `typstage`, `typstage-0.5.1`, `-0.6.0`, `-0.7.0`, `-app`, `-mac-app`, `-textbox` | Eigene Repos/Arbeitskopien von `Loewe1000/typstage`. Dieses Paket ist unabhängig und eigenständig im Universum (Zweig `themes-0.7` ist der aktuelle Stand). |
| `blockst-stage` | Eigenes Repo von `blockst` (steht im Universum). |
| `~/Library/Application Support/typst/packages/preview/` | Enthält `typstage/0.5.0` (aus dem Universum geladen) und einen Ordner `trimino-0.5.0` (Arbeitsstand). |

**Folge:** Vor jedem Umbau den lokalen `schule`-Klon sichern (Commit auf einem Arbeitszweig, nach Rückfrage) und das Repo `Typst-Schule` darauf fast-forwarden. Sonst arbeitet man auf dem veralteten Stand. Mit „Quelle der Wahrheit“ ist hier immer der lokale Stand gemeint.

### 1.2 Pakete im Überblick (jeweils neueste lokale Version)

Spalten: Größe = Ordner der Version, Assets = eingebettete Nicht-Code-Dateien, Zeilen = Typst-Quelltext ohne `docs`, `examples`, `template`.

| Paket | Version | Zweck | Größe | Zeilen | Assets | Docs/Tests |
|---|---|---|---|---|---|---|
| `abbozza` | 0.5.0 | Hathi-Level aus „Abbozza! Worlds“ als Kachelbild | 172 KB | 660 | 14 SVG-Kacheln (`assets/`), Beispiel `level.abz` | `docs/`, `examples/` |
| `angela` | 0.5.0 | Briefvorlage der Angelaschule | 64 KB | 496 | `logo.svg` (16 KB, Schullogo) | `docs/` |
| `arbeitsblatt` | 0.5.0 | Arbeitsblätter, Themes, Kästen, Lücken, Fassungen | 624 KB | 4673 | `thumbnail.png` 308 KB, `processing.sublime-syntax`, `showcase/`, `scripts/` | `docs/`, Tests zentral in `tests/` |
| `aufgaben` | 0.5.0 | Aufgaben, Teilaufgaben, Lösungen, Material, Punkte | 168 KB | 2783 | keine | `docs/` |
| `blockst` | 0.4.1 | Scratch/Blockly/MakeCode/Roberta-Blöcke | 11,7 MB | – | 3 WASM-Dateien (2 MB, 0,9 MB, 0,8 MB), eigenes Repo | **schon im Universum (bis 0.4.3)** |
| `eduki` | 0.1.0 | Materialboxen mit Seitenvorschau | 256 KB | 551 | `mathemensch.png` 228 KB | nur README |
| `energy-sketch` | 0.5.0 | Energiekonten (karierte Spalten) | 60 KB | 697 | keine | `docs/`, `examples/` |
| `flashcards` | 0.5.0 | Lernkarten, 8 je Seite, A4/Letter | 72 KB | 658 | keine, hat `template/` | `docs/`, `examples/` |
| `gutachten` | 0.5.0 | Gutachten schriftliche Abiturprüfung | 112 KB | 1308 | `logo.svg` (Schullogo) | `docs/` |
| `informatik` | 0.5.0 | Caesar, Vigenère, Häufigkeit, Zahlsysteme, ASCII | 84 KB | 1132 | keine | `docs/` |
| `insert-a-word` | 0.5.0 | Lückentexte mit Wortbank | 64 KB | 670 | keine | `docs/`, `examples/` |
| `klassenarbeit` | 0.5.0 | Klassenarbeiten, Erwartungshorizont, Klausurbögen | 608 KB | 1820 | `thumbnail.png` 484 KB, **Schullogo als SVG-Text in `src/internal/logos.typ`** | `docs/` |
| `klausurboegen` | 0.5.0 | A3-Klausurbögen, Ergebnisdruck aus CSV | 136 KB | 2028 | `logo.svg` (Schullogo) | `docs/` |
| `mathematik` | 0.5.0 | Funktionsgraphen, Steckbriefaufgaben, Kreisdiagramme, GeoGebra-Algebra-Ansicht | 132 KB | 2297 | keine | `docs/` |
| `messwerttabellen` | 0.0.1 | Platzhalter („Package for messwerttabellen“), Vorläufer von `physik` | 12 KB | 258 | keine | README |
| `operatoren` | 0.5.0 | Operatorenliste Mathe/Physik | 80 KB | 646 | CSV-Datenbanken (`Mathe.csv`, `Physik.csv`, je auch `-it`) | `docs/` |
| `options` | 0.0.5 | Platzhalter („Package for options“), Zustandsverwaltung | 12 KB | 208 | keine | README |
| `patterns` | 0.5.0 | Karierte/linierte Schreibfelder, flexible Felder | 68 KB | 917 | keine | `docs/` |
| `physik` | 0.5.0 | Messwerttabellen, Regressionen, Schaltzeichen, Konstanten | 152 KB | 2295 | keine | `docs/` |
| `random` | 0.0.1 | 59 Zeilen LCG-Zufall (`shuffle`, `rand`) | 8 KB | 59 | keine | README |
| `schuldocs` | 0.3.1 | Handbuch-/Website-Bau (PDF+HTML aus einer Quelle) | 108 KB | – | `docs.css` | intern |
| `summify` | 0.5.0 | Spickzettel/Zusammenfassungen im Raster, A3 quer | 96 KB | 1253 | keine | `docs/`, `examples/` |
| `trimino` | 0.5.0 | Trimino-/Domino-Legespiele mit Schnittbogen | 1068 KB | 3255 | Doku-Bilder in `docs/assets/` | `docs/`, `examples/` |
| `typlace` | 0.5.0 | Sitzpläne und Sitzordnungs-Suche | 568 KB | 3095 | `optimierer.wasm` 96 KB, Rust-Quelle samt `rust/target/` (228 KB Build-Reste) | `docs/`, `examples/` |
| `typopst` | 0.0.1 | Platzhalter, Zustandshelfer (543 Zeilen) | 24 KB | 543 | keine | README |
| `typstage` | 0.6.0 | Animierte HTML-Vorträge | 12,6 MB | – | eigenes Repo | **schon im Universum (bis 0.3.0, PR 0.6.0 offen)** |

Alle Größen liegen weit unter den Grenzen (Bundle 15 MiB, Archiv 30 MiB), siehe `docs/files.md`. Nur `blockst` und `typstage` sind groß, beide sind schon durch.

Die Prüfwerkzeuge liegen im Namensraum selbst: `tests/` (rund 480 `.typ`-Dateien, `run.sh`) und `tools/cutter/` (Python, Silhouette-Plotter). Beides gehört nicht in die Pakete und wird nicht eingereicht (`docs/tips.md`: Testdateien nicht committen).

### 1.3 Abhängigkeiten

**Zwischen `@schule`-Paketen** (nur Quelltext unter `src/`, `template/`; Docs und Beispiele ausgenommen):

| Paket | importiert aus `@schule` | Wo |
|---|---|---|
| `arbeitsblatt` | `aufgaben`, `patterns`, `insert-a-word`, `energy-sketch`, `mathematik`, `physik`, `informatik`, `operatoren` | `src/lib.typ:31–59` (Wiederausfuhr), `themes.typ:16`, `internal.typ:144`, `helpers.typ:7–8`, `worksheet.typ:9–11` |
| `klassenarbeit` | `arbeitsblatt`, `aufgaben`, `klausurboegen` | `src/lib.typ:16`, `src/internal.typ:43–45` |
| `klausurboegen` | `patterns` (`kariert`) | `src/internal.typ:784`, `:1195` |
| `insert-a-word` | `random` (`shuffle`), `aufgaben` (`has-solutions`) | `src/insert-a-word.typ:1–2` |
| `mathematik` | `physik` (`internal`) | `src/graphs.typ:6` |
| `physik` | `random` (`rand`) | `src/datasets.typ:2` |
| `eduki` | – (nur `@preview/shadowed`) | – |
| `messwerttabellen` | `random` | `lib.typ` |
| Rest | keine | – |

Keine Abhängigkeit haben: `abbozza`, `angela`, `aufgaben`, `energy-sketch`, `flashcards`, `gutachten`, `informatik`, `operatoren`, `patterns`, `summify`, `trimino`, `typlace`, `options`, `random`, `typopst`.

**Auf `@preview`-Pakete** (die genauen Versionen sind alle im Universum vorhanden, geprüft im Index):

| Paket | `@preview`-Abhängigkeiten |
|---|---|
| `abbozza` | cetz 0.3.4 |
| `arbeitsblatt` | cetz 0.4.2, cetz-plot 0.1.3, zebra 0.1.0, unify 0.8.1, fontawesome 0.6.0, colorful-boxes 1.4.3, gentle-clues 1.2.0, codly 1.3.0 |
| `aufgaben` | fontawesome 0.6.0, gentle-clues 1.2.0 |
| `energy-sketch` | cetz 0.5.2 |
| `informatik` | cetz 0.4.2, cetz-plot 0.1.3 |
| `mathematik` | cetz 0.4.2, cetz-plot 0.1.3, zero 0.5.0, fancy-units 0.1.1, eqalc 0.1.3 |
| `patterns`, `trimino` | cetz 0.4.2 |
| `physik` | zap 0.4.0, zero 0.5.0, fancy-units 0.1.1 |
| `eduki` | shadowed 0.2.0 |
| `messwerttabellen` | tablex 0.0.9, unify 0.7.0, zero 0.5.0 |
| `schuldocs` | tidy 0.4.2 |

Hinweis: Das Universum hat von mehreren Paketen neuere Versionen (`cetz` 0.5.3, `codly` 2.0.0, `zap` 0.6.0, `zero` 0.7.1). Beim Umbau je Paket prüfen, ob auf die neuen umgestellt werden soll. Mit alten, noch vorhandenen Versionen laufen die Pakete. Mehrere `cetz`-Versionen im selben Dokument sind erlaubt, kosten aber Ladezeit.

### 1.4 Cluster

| Cluster | Pakete | Bemerkung |
|---|---|---|
| **K1 Arbeitsblatt-Kern** | `aufgaben`, `patterns`, `insert-a-word`, `arbeitsblatt` | `arbeitsblatt` ist der Knoten. Blätter, die `aufgaben` direkt nutzen, teilen sich Zustände (Lösungen an/aus) mit `insert-a-word` über `has-solutions`. |
| **K2 Klassenarbeit** | `klausurboegen`, `klassenarbeit` | `klassenarbeit` baut auf K1 und `klausurboegen` auf. `klausurboegen` braucht nur `patterns`. |
| **K3 Fachbausteine** | `mathematik`, `physik`, `informatik`, `operatoren`, `energy-sketch` | Von `arbeitsblatt` eingebunden, sonst frei. Einzige Kante untereinander: `mathematik`→`physik`. |
| **K4 Eigenständig** | `summify`, `flashcards`, `trimino`, `typlace`, `abbozza` | Keine Kante zu anderen. Sofort einzeln einreichbar. |
| **K5 Schul-/projektgebunden** | `angela`, `gutachten`, `eduki` | Siehe Abschnitt 3. |
| **K6 Altlasten/Werkzeug** | `messwerttabellen`, `options`, `random`, `typopst`, `schuldocs` | Nicht einreichen. |
| Schon im Universum | `blockst`, `typstage`, `brainroot` | Eigene Namen, eigene Repos. Außerhalb der Familie. |

### 1.5 Nutzung außerhalb der Pakete (nur gezählt, nichts geändert)

| Ort | Dateien mit `@schule/…` | Häufigste Importe |
|---|---|---|
| `GitHub/eduki` | 403 | `arbeitsblatt` 376× (0.3.2: 299×, 0.5.0: 56×, 0.4.0: 12×, ältere), `informatik` 19×, `typstage` 14×, `mathematik` 8×, `summify` 5×, `blockst` 4×, `random` 3×, `flashcards` 3×, `trimino` 1×, `eduki` 1× |
| `~/Documents/klassenarchiv-quellen` (Mathematik 375, Physik 360, Informatik 154, Seminarfach 46) | 935 | fast nur `arbeitsblatt` (0.2.4: 310×, 0.2.1: 108×, 0.2.2, 0.1.6, 0.1.7, …), dazu `klassenarbeit` 0.1.2 29× |
| `GitHub/AO` | 33 | `arbeitsblatt` 0.2.4 (19×), `summify` 0.1.0 (18×), je einmal `schuldocs`, `random`, `physik`, `patterns`, `operatoren`, `mathematik`, `insert-a-word`, `informatik`, `energy-sketch` |
| `GitHub/Cornelsen` | 0 | Python-Projekt, kein Typst |
| `typstage-*`-Ordner | je 4–5 | Docs/Beispiele, nutzen `@schule/…` |

**Wichtigste Erkenntnis:** Fast alle Dokumente pinnen eine alte Version (0.2.4, 0.3.2 …), nicht 0.5.0. Sie importieren weiter aus `@schule`, solange dort die alten Ordner liegen. Eine Umstellung der rund 1400 Bestandsdateien ist **nicht nötig** und wird nicht empfohlen. Nur neue Dokumente (und die Instagram-Beispiele) nutzen die `@preview`-Namen.

---

## 2. Auftrennung und Entkopplung

### 2.1 Grundsatz

Das Universum erlaubt Abhängigkeiten auf andere Universumspakete (nur `@preview`, nichts Lokales). Unabhängig im Sinne von „einzeln einreichbar“ heißt also: jedes Paket importiert ausschließlich Universumspakete, und die Abhängigkeiten sind vorher veröffentlicht. Es heißt nicht, dass es gar keine Abhängigkeiten geben darf. Ich dupliziere deshalb nur Kleinigkeiten (unter ca. 100 Zeilen) und halte echte Bibliotheken getrennt.

### 2.2 Vier Entkopplungen

| # | Kante | Maßnahme | Aufwand |
|---|---|---|---|
| E1 | `random` → `physik`, `insert-a-word` | `random` (59 Zeilen LCG) als interne Datei `src/zufall.typ` in beide Pakete kopieren. Kein eigenes Paket. Prüfen, dass `shuffle` und `rand` gleiche Ergebnisse liefern (Tests `v05-physik-*`, `v05-insert-a-word-*`). | 2 h |
| E2 | `mathematik` → `physik.internal` | Die benutzten Hilfen aus `physik` (Datensatz-Normalisierung, Einheiten) in `mathematik/src/` einkopieren oder die Funktion `graphen` so umbauen, dass sie einen neutralen Datensatz als `dictionary` nimmt. Danach `mathematik` ohne `physik`. (`graphs.typ:6`, `:598`) | 0,5–1 Tag |
| E3 | `insert-a-word` → `aufgaben.has-solutions` | Eigenen Schalter `solutions: auto`: `auto` fragt `aufgaben` nur, wenn `mm-aufgaben` im selben Dokument geladen ist, sonst Parameter. Einfacher: die drei Zeilen Zustandslogik aus `aufgaben` kopieren und gleichen Zustandsschlüssel benutzen, damit beide Pakete weiter zusammenspielen. Gleicher Schlüssel bleibt bindend und muss in der Doku stehen. | 0,5 Tag |
| E4 | Schullogo und Schulfarben in `klassenarbeit`/`klausurboegen` | Standard `logo: auto` löst heute auf das Schullogo auf (`klausurboegen/src/internal.typ:336`, `klassenarbeit/src/internal/logos.typ:2`). Auf `logo: none` als Standard umstellen, `logos.typ` samt `logo.svg` löschen, Doku und Tests anpassen. Folge: Bestandsdokumente mit `auto` ändern ihr Aussehen. Deshalb nur im neuen Paket, nicht in alten `@schule`-Versionen. | 0,5 Tag |

### 2.3 `arbeitsblatt` (Knoten) schlank machen

Heute führt `#import "@schule/arbeitsblatt:0.5.0": *` Wiederausfuhren von acht Paketen mit sich (`lib.typ:31–59`), und die Fachbausteine rutschen ohne eigenen Import ins Dokument. Das ist die Annehmlichkeit, die im Reel gut aussieht („ein Import“), aber sie bindet jede Veröffentlichung an acht andere.

Empfehlung in zwei Stufen:

1. **Welle 1–2:** `mm-arbeitsblatt` 0.5.0 hängt nur von `mm-aufgaben`, `mm-raster`, `mm-luecken` ab (die drei, die die Funktionen `aufgabe`, `kariert`, `luecke` liefern). Die Fachbausteine (`mm-mathe`, `mm-physik`, `mm-informatik`, `mm-operatoren`, `mm-energie`) werden nicht mehr wiederausgeführt. Wer sie braucht, importiert sie selbst, das ist ein Zeilenzusatz.
2. **Später (optional):** ein Meta-Paket `mm-alles` (nur `lib.typ` mit `#import … : *` der Fachpakete), falls der Ein-Import-Komfort fehlt. Das ist Kosmetik und kostet wenig, aber erst nach der Veröffentlichung der Fachpakete.

Prüfen: Welche Teile von `arbeitsblatt` (Themes, Kästen, `helpers.typ`) rufen die Fachbausteine auf? Laut `grep` nur `lib.typ`. Das ist beim Umbau zu bestätigen (Prüfpunkt, kein Befund).

### 2.4 Namensschemata (geprüft, alle Namen frei)

Prüfung: Name im Index nicht vorhanden **und** kein Name mit Abstand 1 (Levenshtein) im Index **und** keine PR mit diesem Präfix offen oder gemerged (`gh search prs --repo typst/packages`). Ergebnis: alle Namen aller drei Schemata sind frei, auch `mathemenschen-…`. Es gibt keinen Treffer für die Präfixe `mm-`, `lehr-`, `kreide-` oder `mathemensch*` im Index. (Treffer auf „mm-“ in der PR-Suche sind Titel ohne Bezug, etwa `meshpad`, `hortulus`.)

| Paket (alt) | **A: `mm-`** (empfohlen) | B: `lehr-` | C: `kreide-` |
|---|---|---|---|
| `arbeitsblatt` | `mm-arbeitsblatt` | `lehr-arbeitsblatt` | `kreide-arbeitsblatt` |
| `aufgaben` | `mm-aufgaben` | `lehr-aufgaben` | `kreide-aufgaben` |
| `klassenarbeit` | `mm-klassenarbeit` | `lehr-klassenarbeit` | `kreide-klassenarbeit` |
| `klausurboegen` | `mm-klausurbogen` | `lehr-klausurbogen` | `kreide-klausurbogen` |
| `patterns` | `mm-raster` | `lehr-raster` | `kreide-raster` |
| `insert-a-word` | `mm-luecken` | `lehr-luecken` | `kreide-luecken` |
| `mathematik` | `mm-mathe` | `lehr-mathe` | `kreide-mathe` |
| `physik` | `mm-physik` | `lehr-physik` | `kreide-physik` |
| `informatik` | `mm-informatik` | `lehr-informatik` | `kreide-informatik` |
| `operatoren` | `mm-operatoren` | `lehr-operatoren` | `kreide-operatoren` |
| `summify` | `mm-spickzettel` | `lehr-spickzettel` | `kreide-spickzettel` |
| `flashcards` | `mm-lernkarten` | `lehr-lernkarten` | `kreide-lernkarten` |
| `trimino` | `mm-trimino` | `lehr-trimino` | `kreide-trimino` |
| `typlace` | `mm-sitzplan` | `lehr-sitzplan` | `kreide-sitzplan` |
| `abbozza` | `mm-hathi` | `lehr-hathi` | `kreide-hathi` |
| `energy-sketch` | `mm-energie` | `lehr-energie` | `kreide-energie` |
| `gutachten` (später, neu gebaut) | `mm-gutachten` | `lehr-gutachten` | `kreide-gutachten` |
| `angela`, `eduki` | nicht veröffentlichen | – | – |
| `blockst`, `typstage`, `brainroot` | bleiben | bleiben | bleiben |

Bewertung gegen die Namensregeln (`docs/manifest.md`, „Naming rules“):

| Kriterium | A `mm-` | B `lehr-` | C `kreide-` |
|---|---|---|---|
| Regel „nicht der kanonische Name“ | Das Präfix macht den Namen eindeutig. Vergleichbares Muster im Universum: `cetz-plot`. Rest-Risiko: Gutachter könnten `mm-aufgaben` als zu generisch ansehen. Gegenmittel: starke Schlüsselwörter (`aufgaben`, `arbeitsblatt`, `worksheet`, `exam`) und englische Beschreibung. | Wie A. | Wie A. Der eigene Klang hilft. |
| Familienzugehörigkeit | Sofort erkennbar, passt zu `@mathemenschen` | Erkennbar, neutral | Erkennbar, ohne Marke |
| Länge | kurz (`mm-` = 3 Zeichen) | 5 | 7 |
| Fallen | `mm` liest sich auch als Millimeter. In einer Zeile `#import "@preview/mm-aufgaben:0.5.0"` unproblematisch. | „Lehr“ kann in anderen Namen verwechselt werden | – |
| Marke | Bindet an den Instagram-Auftritt. Das ist Absicht, aber ein späterer Namenswechsel ist teuer (Universum löscht nicht). | neutral | neutral |
| Vorlagenregel („eindeutiger, nicht beschreibender Teil + beschreibender Teil“) | erfüllt, `mm` ist der eindeutige Teil | erfüllt | erfüllt |

**Empfehlung A.** Begründung: kürzester Name, Anschluss an das Reel-Vorhaben, vollständig frei. B ist die neutrale Reserve, falls dir die Bindung an die Marke nicht gefällt. Ein Name pro Paket muss nach der Veröffentlichung für immer so bleiben (`docs/README.md`: „By submitting a package, you agree that it is here to stay“). Deshalb die Entscheidung vor Welle 1.

Zur Anschlussfähigkeit: `typstage`, `blockst`, `brainroot` tragen bereits Eigennamen und bleiben so. Ein Wort in der README genügt („gehört zur Mathemenschen-Familie“), kein Umbenennen.

### 2.5 Entscheidung je Paket

Aufwand grob: S = bis 1 Tag, M = 2–3 Tage, L = bis 1 Woche, XL = mehr als 1 Woche (je ohne Wartezeit der Prüfer).

| Paket | Urteil | Begründung | Aufwand |
|---|---|---|---|
| `summify` → `mm-spickzettel` | **bereit** (Welle 1) | Keine Abhängigkeit, keine Assets, keine privaten Daten. Kleine Aufgaben: Namen, LICENSE, Schriften-Rückfall, README-Bilder. | S |
| `flashcards` → `mm-lernkarten` | **bereit** (Welle 1) | Wie `summify`, hat eine Vorlage (`template/lernkarten.typ`) und braucht daher Thumbnail (≥1080 px lange Kante) und `[template]`. | S |
| `typlace` → `mm-sitzplan` | **bereit** (Welle 1) | Keine Abhängigkeit. Nacharbeit: Beispielnamen („Ben Schulz“ trägt den Autorennamen) ersetzen, `rust/target/` und `docs/` ausschließen oder nicht committen, WASM-Quelle in `rust/src` im Archiv lassen, Hinweis zum WASM in der README (Universum erlaubt WASM-Plugins, Kategorie `integration`). | S–M |
| `trimino` → `mm-trimino` | **bereit nach Prüfung** (Welle 2) | Eine Abhängigkeit (cetz). Schriften: `Myriad Pro`, `Fira Sans`, `SF Pro Rounded`, `Helvetica Neue` in Themes. Theme-Schriften auf freie ersetzen. Doku-Bilder (1 MB) per `exclude`. | M |
| `insert-a-word` → `mm-luecken` | **braucht Umbau** (Welle 1, kleiner Umbau) | E1, E3. Danach unabhängig. Sehr wirkungsvoll fürs Reel („Wörter werden zu Lücken“). | S |
| `patterns` → `mm-raster` | **bereit** (Welle 1) | Nur cetz. Kariert/liniert ist der kleinste sichtbare Baustein, den `mm-klausurbogen` braucht. | S |
| `aufgaben` → `mm-aufgaben` | **bereit nach Prüfung** (Welle 1) | Nur `fontawesome`, `gentle-clues`. Kern des Ökosystems. Prüfen: Schriften, Doku-Beispiele (Schulbuchaufgaben?), Namen der Optionen. | M |
| `arbeitsblatt` → `mm-arbeitsblatt` | **braucht Umbau** (Welle 2) | Größtes Paket (4673 Zeilen, 8 `@preview`-Abhängigkeiten, 13 Schriften in Themes inklusive `Myriad Pro`, `Avenir Next`, `Futura`, `Gill Sans`). Schlank machen (2.3), Themes-Schriften mit offenen Rückfällen, Thumbnail 308 KB ist da, `showcase/` und `scripts/` ausschließen. | L |
| `klausurboegen` → `mm-klausurbogen` | **braucht Umbau** (Welle 2) | E4 (Schullogo), `Myriad Pro` (4×). Hängt nur von `mm-raster` ab. | M |
| `klassenarbeit` → `mm-klassenarbeit` | **braucht Umbau** (Welle 3) | E4, drei Abhängigkeiten (`mm-arbeitsblatt`, `mm-aufgaben`, `mm-klausurbogen`), Vorlage mit Thumbnail 484 KB. Kommt zuletzt der Kette. | L |
| `physik` → `mm-physik` | **braucht Umbau** (Welle 2) | E1. Abhängig von `zap`, `zero`, `fancy-units`. Nur Schriften-Prüfung und Doku. | M |
| `mathematik` → `mm-mathe` | **braucht Umbau** (Welle 2) | E2. Sonst Docs mit Verweis auf `physik 0.0.2` (`graphs.typ:598`) bereinigen. | M |
| `informatik` → `mm-informatik` | **bereit nach Prüfung** (Welle 2) | cetz und cetz-plot. `SF Mono` ersetzen. | S–M |
| `operatoren` → `mm-operatoren` | **bereit** (Welle 2) | Keine Abhängigkeit. CSV-Datenbanken der Operatoren prüfen: sie sind Schulwissen (Operatoren der KMK-Bildungsstandards/EPA), aber Wortlaute aus Handreichungen Dritter müssen neu formuliert oder belegt sein. | S–M |
| `energy-sketch` → `mm-energie` | **bereit** (Welle 3) | Nur cetz. Kleines Fachpaket. | S |
| `abbozza` → `mm-hathi` | **zurückstellen**, bis Lizenz geklärt | 14 SVG-Kacheln aus dem Lernspiel „Abbozza! Worlds“. Ohne dokumentierte Weitergabeerlaubnis des Rechteinhabers nicht einreichbar (`docs/licensing.md`, „Copyrighted material“). Schnelle Prüfung: Lizenz des Projekts nachlesen und notieren. Fällt sie freundlich aus, wird das Paket S. | S (+ Klärung) |
| `gutachten` → `mm-gutachten` | **zurückstellen / nur neu gebaut** | Siehe Abschnitt 3. Standard: nicht veröffentlichen. | M, wenn doch |
| `angela` | **nie** | Siehe Abschnitt 3. | – |
| `eduki` | **nie** (so wie es ist) | Bindung an `eduki-werkstatt`, Logo `mathemensch.png`, Dateipfade. | – |
| `messwerttabellen`, `options`, `typopst`, `random` | **entfallen** | Platzhalter-Beschreibung „Package for …“, alt (0.0.x), durch `physik` bzw. interne Dateien ersetzt, keine Nutzung in aktuellen Paketen (außer `random`: einkopieren, E1). | – |
| `schuldocs` | **nie** (Werkzeug) | Baut die eigenen Handbücher, hängt von `tidy` und eigenen Docs ab. | – |
| `blockst`, `typstage` | **schon da** | Eigene Repos, laufender Prozess. Pflege dort. `typstage:0.6.0` ist als `Loewe1000`-PR offen, siehe 6. | – |

### 2.6 Einreichreihenfolge nach Abhängigkeit

Die Reihenfolge ergibt sich aus: erst Blätter ohne Abhängigkeit, dann jene, die darauf aufbauen. Das Universum braucht für jeden Zwischenstand ein veröffentlichtes Paket (Index-Wartezeit bis zu 30 min nach Merge, `docs/README.md`).

```
Welle 1: mm-raster   mm-aufgaben   mm-luecken   mm-spickzettel   mm-lernkarten   mm-sitzplan
                 \        |            |
Welle 2:   mm-klausurbogen   mm-arbeitsblatt   mm-physik → mm-mathe   mm-informatik   mm-operatoren   mm-trimino
                      \           |
Welle 3:                 mm-klassenarbeit        mm-energie   (mm-hathi, mm-gutachten falls geklärt)
```

`mm-luecken` benötigt nach E3 nicht mehr `mm-aufgaben`; `mm-mathe` nach E2 nicht mehr `mm-physik`. Reihenfolge innerhalb der Wellen frei. Pro PR ein Paket (Regel: ein Paket pro PR, siehe `docs/README.md`).

---

## 3. Private und schulspezifische Informationen

Methode: Volltextsuche in der jeweils neuesten Version jedes Pakets (Quelltext, Doku, README, CSV, JSON, SVG, Skripte; ohne `target/`) nach Namen, Schulnamen, Adressen, E-Mail-Adressen, Pfaden (`/Users/`, `/Volumes/`), Diensten (Fobizz, IServ, Nextcloud), Zugangsdaten (`api-key`, `token`, `secret`, Passwörter), Schulbuchhinweisen und Schriftnamen. Skript: `scratchpad/scan.py` (nicht Teil des Repos).

**Ergebnis kurz:** Keine Zugangsdaten, keine Tokens, keine E-Mail-Adressen, keine absoluten Pfade (`/Users/…`), keine internen URLs, keine echten Schüler-, Klassen- oder Lehrerdaten in den **aktuellen** Versionen der Fachpakete. Die Funde betreffen Schulidentität, Logo, Mitautor, Schriften und Altversionen.

### 3.1 Fundstellen

Zeilen beziehen sich auf die jeweils neueste lokale Version.

| # | Art | Fundstelle | Maßnahme |
|---|---|---|---|
| F1 | Schulname „Angelaschule Osnabrück“, Schulträger („Schulstiftung im Bistum Osnabrück“) | `angela/0.5.0/typst.toml:6`, `README.md:3`, `docs/docs.typ:5`, `docs/content.typ:5,12,104,151`, `src/lib.typ:1`, `src/brief.typ:3,6,9,11,38,43` | Paket `angela` nicht veröffentlichen. |
| F2 | Schuladresse (Straße, PLZ) in Beispiel | `angela/0.5.0/docs/content.typ:59,104,110` | Wie F1. |
| F3 | Schullogo (SVG, 16 KB, in drei Paketen byte-gleich) | `angela/0.5.0/logo.svg`, `gutachten/0.5.0/logo.svg`, `klausurboegen/0.5.0/logo.svg`; Verwendung `gutachten/src/gutachten.typ:378` | Aus `klausurboegen` und `gutachten` entfernen. Das Logo ist eine Marke Dritter (Schule), keine Weitergabeerlaubnis dokumentiert (`docs/licensing.md`). |
| F4 | Schullogo als SVG-Text im Quelltext | `klassenarbeit/0.5.0/src/internal/logos.typ:2` (Schlüssel `angela`); aufgelöst über `src/internal.typ:20,660`; Standard `logo: auto` in `klassenarbeit.typ:93`, `internal.typ:90` | E4: `logos.typ` löschen, Standard `none`. Doku (`klassenarbeit.typ:50`, `klausurboegen.typ:33`, `internal.typ:336`) ändern. |
| F5 | Schulfarben „Dunkelblau/Hellblau der Angelaschule“ (RGB-Werte), `angela-dark` | `angela/0.5.0/src/brief.typ:3–6`, Docs | Nur in `angela`. Falls generische Farben gebraucht werden, neu benennen. |
| F6 | Schrift „Lucida Grande“, „Arial“, „Calibri“ (nur Apple/Microsoft) | `angela/src/brief.typ:12,38`; `gutachten/src/gutachten.typ` (Briefkopf, Altversion 0.0.1 `gutachten.typ:86–87`) | Mit F1/F3 erledigt. |
| F7 | Autor „Alexander Schulz“ in Manifest/Docs | `insert-a-word/typst.toml:6`, `typlace/typst.toml:6`, `eduki/typst.toml:5`, Docs von `abbozza`, `operatoren`, `insert-a-word` | Ist gewollt (Autorenangabe). Einheitlich als `Alexander Schulz <@Loewe1000>` (wie bei `typstage`, `blockst`). |
| F8 | Mitautor „Lukas Köhl“ (Name, in 8 Manifesten, Docs) | `arbeitsblatt/typst.toml:6`, `aufgaben/typst.toml:6`, `klassenarbeit/typst.toml:6`, `klassenarbeit/README.md:71`, `klausurboegen/typst.toml:6`, `patterns/typst.toml:6`, `schuldocs/typst.toml:5`, `README.md:33`, `src/bundle.typ:287`; Docs von `informatik`, `mathematik`, `physik` | Zustimmung einholen (Entscheidung 2). Ohne Zustimmung Namen entfernen **und** seine Beiträge prüfen (42 von 330 Commits an den Kernpaketen stammen von ihm). |
| F9 | Beispielname „Ben Schulz“ in Sitzplan-Wünschen (gleicht dem Autorennamen) | `typlace/README.md:51–53,88`, `docs/content.typ:125–127,181`, `examples/wuensche.csv:2–4`, `src/data.typ:21–23`, `src/optimizer.typ:469` | Alle Beispielnamen eindeutig erfunden (z. B. Zufallsnamen aus Namensliste ohne Bezug), „Ben Schulz“ ersetzen. Sonst sind „Anna Meier“, „Clara Weiß“, „Max Klein“ unkritisch (erfundene Namen). |
| F10 | Beispielperson „Herr Mustermann“ (Briefempfänger) | `angela/docs/content.typ:118` | Entfällt mit `angela`. |
| F11 | Beispiele mit Pseudoprüfern „Herr Schulz“, „Herr Köhl“ | `gutachten/0.0.1/Beispiel.typ:6–7,46` (Altversion), ähnliche Muster in `typstage/examples/schul-themes.typ:20` | In 0.5.0 nicht mehr vorhanden. `gutachten` wäre sowieso neu zu bauen. |
| F12 | Bezug auf Landes-/Prüfungsrecht (Abitur Niedersachsen: „Gutachten über schriftliche Abiturprüfungen“, Note der Oberstufe, Unterschriftszeilen, Kürzel) | `gutachten/typst.toml:6`, `README.md:3`, `docs/content.typ:6,75`, `src/gutachten.typ:36,262,380` | Kein Geheimnis, aber nur für eine Prüfungsordnung gültig. Wenig Nutzen für andere. Entscheidung unten. |
| F13 | Logo „mathemensch.png“ (eigenes Logo, 228 KB) | `eduki/0.1.0/src/mathemensch.png` | Nur im Paket `eduki` (privat). |
| F14 | Projektbindung: Pfade zu eigenen PDF-Dateien im Beispiel („pages/Mathe LK/…“), `base-path` | `eduki/0.1.0/README.md` | Paket `eduki` bleibt privat. |
| F15 | Schulbuch-/Lehrwerksbezug: nur Stilbezeichnung („wie ein modernes Schulbuch“, Theme `atlas`) | `arbeitsblatt/src/themes.typ:146`, `trimino/src/internal.typ:462` | Unkritisch. Es gibt keine Schulbuchaufgaben und keinen Schulbuchtext in den Paketen. (Ordner `GitHub/Cornelsen` ist ein Python-Projekt außerhalb der Pakete, nicht Teil der Veröffentlichung.) |
| F16 | Schriften mit Lizenzbeschränkung als Schriftname im Code (keine Schriftdatei im Paket; keine `.ttf/.otf` gefunden) | `arbeitsblatt` 13 Namen (u. a. `Myriad Pro`, `Avenir Next`, `Futura`, `Gill Sans`, `Helvetica Neue`, `SF Pro Rounded`, `SF Mono`, `Iowan Old Style`), `klausurboegen` `Myriad Pro` 4×, `klassenarbeit` 1×, `trimino` 4 Namen, `informatik` `SF Mono`, `gutachten` `Fira Math` | Kein Verstoß (Namen sind keine Dateien), aber das Ergebnis hängt von lokal installierten Schriften ab. Offene Rückfälle (Fira Sans/Math, Lato, PT Sans, Libertinus, New Computer Modern) eintragen, README mit Empfehlung (`docs/resources.md`: „Fonts are not supported in packages“). |
| F17 | Drittanbieter-Assets: Abbozza-Kacheln (14 SVG), Doku-Bild | `abbozza/0.5.0/assets/*.svg` | Rechte klären (Entscheidung 7). |
| F18 | Personenbezogene Daten in **Git-Metadaten**: dienstliche Schul-E-Mail von Alexander Schulz (27 Commits), private Mailadressen (2 Formen, 555 Commits), Uni-Adresse von Lukas Köhl (56 Commits) | `git log` im lokalen `schule`-Klon (Namen sind Quellen, Adressen hier absichtlich nicht aufgeführt) | In die PRs gelangt nur der Dateibaum, nicht die Historie. Falls das Monorepo öffentlich ist (die Pages-Seite ist es), stehen die Adressen schon dort. Prüfen, ob die Schul-Mail öffentlich bleiben soll, sonst Historie mit `git filter-repo` umschreiben (nur nach Rückfrage, weil zerstörend). |
| F19 | Test- und Plandateien mit Fachbezug im Namensraum-Repo (`tests/` mit 480 Dateien, `plan-0.4/` mit 535 KB, `tools/cutter/`) | Wurzel von `schule/` | Gehören nicht in die Pakete. Beim Release nicht kopieren. Vorher auf Namen durchsehen: eine Stichprobe nach Schüler- und Lehrernamen war leer, vollständig prüfen wegen 480 Dateien. |
| F20 | Hinweise auf Desmos-Schlüssel („api-key“ ist ein Parameter, kein Schlüssel) | `typstage` | Kein Geheimnis: es steht nur ein Platzhalter `demo-key`. Prüfen vor dem 0.6.0-PR, dass kein echter Schlüssel in `examples/` oder `.github/scripts/desmos-probe.typ` steht. |

Nicht gefunden (Prüfung ohne Treffer): E-Mail-Adressen und Telefonnummern im Paketinhalt, Pfade `/Users/` und `/Volumes/`, Zugangsdaten und Tokens, URLs interner Dienste (Fobizz, IServ, Nextcloud, private IPs), Namen echter Schüler, Klassenlisten, Notenlisten.

### 3.2 Entscheidung zu `angela` und `gutachten`

| Paket | Entscheidung | Begründung |
|---|---|---|
| `angela` | **Nicht veröffentlichen.** | Der gesamte Zweck ist der Briefkopf einer bestimmten Schule samt Logo und Adresse. Anonymisiert bleibt nur ein Brief mit einer blauen Linie, den es im Universum schon vielfach gibt (Kategorie `office`). Das Logo der Schule darf ohne ausdrückliche Erlaubnis des Rechteinhabers nicht verteilt werden. Dient weiter lokal über `@schule`. |
| `gutachten` | **Zunächst nicht veröffentlichen.** Option: später als `mm-gutachten` neu gebaut ohne Schullogo, ohne Schulnamen, ohne Landesbezug im Text, mit Lizenz und englischer Beschreibung. | Das Format folgt einem Prüfungsformular des Landes. Der Nutzen für andere Lehrkräfte ist klein, der Anonymisierungsaufwand mittel (F3, F6, F12). Einzelstück und nicht Ziel des Reels. |
| `eduki` | **Nicht veröffentlichen.** | Gehört zum privaten `eduki-werkstatt`-Projekt (F13, F14). |
| `schuldocs` | **Nicht veröffentlichen.** | Internes Bauwerkzeug mit Autorenangaben (F8). |

---

## 4. Technischer Migrationsweg

### 4.1 Schritte pro Paket (Reihenfolge einhalten)

1. **Sichern:** lokalen `schule`-Klon committen (auf einem Arbeitszweig, nur nach deiner Freigabe), `Typst-Schule` darauf aktualisieren. Danach Arbeitszweig `universum`.
2. **Neues Verzeichnis** `packages/mm-<name>/0.5.0/` im Monorepo anlegen (siehe 4.4). Nur Dateien kopieren, die ins Paket gehören (`typst.toml`, `LICENSE`, `README.md`, `src/`, bei Vorlage `template/` und `thumbnail.png`, sowie die in README verlinkten Bilder/PDFs).
3. **Importe umstellen** mit einem Skript (Beispiel, Regelwerk liegt in `plan-0.4/prototyp-codemod.py` als Vorbild):
   - `@schule/aufgaben:0.5.0` → `@preview/mm-aufgaben:0.5.0` (Zuordnungstabelle in 4.2).
   - Alle Fundstellen in `src/`, `template/`, `examples/`, `docs/`, README-Codeblöcken und Test-Dateien.
   - Interne Hilfen wie `package-name` (Fehlermeldungen nennen den Paketnamen, z. B. `klausurboegen/src/internal.typ:63`) auf den neuen Namen umstellen. Die Fehlertexte nennen heute `klausurboegen` im Wortlaut.
   - Relative Importe in **Beispiel- und Vorlagendateien** durch volle Paketangabe ersetzen (Pflicht für Vorlagen, `docs/typst.md`).
4. **Manifest** nach Abschnitt 5.1 ausfüllen.
5. **Entkopplungen** E1–E4 für dieses Paket.
6. **Schriften** auf Rückfälle umstellen (F16).
7. **Private Daten** entfernen (Tabelle 3.1).
8. **Prüfen:** `typst compile` aller Beispiele; `typst-package-check` (`github.com/typst/package-check`, laut `docs/manifest.md`) lokal laufen lassen; die Tests aus `tests/` auf die neuen Namen umschreiben und grün bekommen; README-Codeblöcke prüfen (sie werden vom Package-Check kompiliert, `docs/documentation.md`).
9. **Lokal installieren** unter `@preview` (Symlink `~/Library/Application Support/typst/packages/preview/mm-…/0.5.0`), mit `typst init @preview/mm-…:0.1.0` die Vorlage testen (Vorgehen laut `docs/manifest.md`, „Templates“).
10. **Einreichen** erst nach deiner Freigabe: Fork von `typst/packages`, Sparse-Checkout (`docs/tips.md`), Ordner `packages/preview/mm-…/0.5.0/` füllen (kopieren, keine Submodule), ein PR pro Paket mit Titel `mm-…:0.1.0`.

### 4.2 Zuordnungstabelle (alt → neu)

| `@schule/` | Letzte lokale Version | `@preview/` (Schema A) | Startversion |
|---|---|---|---|
| `abbozza` | 0.5.0 | `mm-hathi` | 0.5.0 |
| `arbeitsblatt` | 0.5.0 | `mm-arbeitsblatt` | 0.5.0 |
| `aufgaben` | 0.5.0 | `mm-aufgaben` | 0.5.0 |
| `energy-sketch` | 0.5.0 | `mm-energie` | 0.5.0 |
| `flashcards` | 0.5.0 | `mm-lernkarten` | 0.5.0 |
| `informatik` | 0.5.0 | `mm-informatik` | 0.5.0 |
| `insert-a-word` | 0.5.0 | `mm-luecken` | 0.5.0 |
| `klassenarbeit` | 0.5.0 | `mm-klassenarbeit` | 0.5.0 |
| `klausurboegen` | 0.5.0 | `mm-klausurbogen` | 0.5.0 |
| `mathematik` | 0.5.0 | `mm-mathe` | 0.5.0 |
| `operatoren` | 0.5.0 | `mm-operatoren` | 0.5.0 |
| `patterns` | 0.5.0 | `mm-raster` | 0.5.0 |
| `physik` | 0.5.0 | `mm-physik` | 0.5.0 |
| `summify` | 0.5.0 | `mm-spickzettel` | 0.5.0 |
| `trimino` | 0.5.0 | `mm-trimino` | 0.5.0 |
| `typlace` | 0.5.0 | `mm-sitzplan` | 0.5.0 |
| `gutachten`, `angela`, `eduki`, `schuldocs`, `random`, `options`, `typopst`, `messwerttabellen` | – | nicht veröffentlicht | – |

### 4.3 Versionierung und Änderungsprotokoll

Startversion **0.5.0** (entschieden, siehe oben; die folgende Begründung für 0.1.0 ist damit überholt, bleibt als Abwägung stehen): Nach SemVer bedeutet `0.x`, dass Änderungen zulässig sind. Das passt, weil nach der Veröffentlichung Rückmeldungen von Lehrkräften zu erwarten sind und eine Universumsversion unveränderlich ist. Die internen Nummern 0.5.0 stammen aus einem anderen Zählsystem („Linie 0.5.0“ = Namensvereinheitlichung) und würden Nutzern falschen Reifegrad vortäuschen. Alternative: 0.5.0 beibehalten, dann bleibt die Beziehung zu `@schule` sichtbar. Dagegen spricht: Sprung von nichts auf 0.5.0 wirkt beliebig.

Je Paket eine Datei `CHANGELOG.md` im Paket (kurz: Version, Datum, was neu ist), mit Eintrag „0.5.0: erste Veröffentlichung, entspricht `@schule/<name>:0.5.0` ohne Schullogo und mit neuen Namen“. Eine Datei `docs/ZUORDNUNG.md` im Monorepo hält die Tabelle 4.2 fest.

### 4.4 Repo-Aufbau (Monorepo)

```
<monorepo>/
  packages/<neuer-name>/<version>/{typst.toml,LICENSE,README.md,src/,template/,examples/,docs/}
  tests/                 (aus schule/tests, auf neue Namen umgeschrieben)
  tools/release.sh       (kopiert ein Paket, ohne docs/tests/target, in den Fork von typst/packages)
  tools/umstellen.py     (Importe alt → neu, Quelle: plan-0.4/prototyp-codemod.py)
  tools/pruefen.sh       (compile-all, package-check, Größe)
  CHANGELOG.md, LICENSE
```

Das heutige Repo `Loewe1000/Typst-Schule` kann Monorepo bleiben (Website liegt schon bei `loewe1000.github.io/Typst-Schule/`). Das Manifest-Feld `repository` zeigt dann auf dasselbe Repo, `homepage` auf die Handbuchseite des Pakets. Hinweis `docs/manifest.md`: Hat das Paket keine eigene Webseite, `homepage` weglassen. Ein Handbuch auf Pages zählt als Webseite.

Zu klären: Der Name `Typst-Schule` und der Namensraum `schule` sprechen gegen das neue Branding. Ein neues Repo `mathemenschen-typst` (Beispielname) mit sauberer Historie oder eine Umbenennung (GitHub leitet automatisch weiter) wäre sinnvoll. Nur auf Anweisung.

### 4.5 Übergangszeit: beide Namen

| Ziel | Mittel |
|---|---|
| Alte Dokumente laufen unverändert | Alle bisherigen `@schule/…`-Ordner bleiben unverändert liegen (heute schon so). Keine Änderung nötig. |
| Neue Dokumente nutzen neue Namen | Importe `@preview/mm-…:0.5.0`. |
| Mischbetrieb im selben Dokument | Beide Namensräume gleichzeitig laden ist möglich. Zustände (z. B. Lösungen an/aus) werden aber pro Paket geführt: ein Dokument sollte nicht gleichzeitig `@schule/aufgaben` und `@preview/mm-aufgaben` benutzen. Zustandsschlüssel in `mm-aufgaben` erhalten ein neues Präfix und kollidieren so nicht. |
| Alias-Pakete (optional) | Für den lokalen Namensraum neue Ordner `schule/<alt>/0.6.0/` mit nur einem `lib.typ`: `#import "@preview/mm-<neu>:0.5.0": *`. So kann eine Lehrkraft (du) Dateien mit `@schule/arbeitsblatt:0.6.0` auf die neue Quelle zeigen lassen, ohne die Dateien zu ändern. Aufwand 1 Tag für alle. Lohnt sich nur, wenn du die Bestandsdateien auf die Universumsversion heben willst. Mein Rat: nicht anfangen, solange alte Pins funktionieren. |
| Aufräumen | Wenn Welle 1–3 stehen: README im Namensraum mit Zuordnungstabelle und Hinweis „neue Dokumente → @preview/mm-…“. Die Regel „veröffentlichte Version ist eingefroren“ aus dem aktuellen README (`README.md`, Abschnitt Versionen) und das Skript `versionen-pruefen.py` müssen auf die neuen Namen angepasst werden. |

### 4.6 Was in deinen Dateien umzustellen wäre (nur Umfang, nicht ändern)

Wenn du die Bestände doch heben willst: `eduki` 403 Dateien, `klassenarchiv-quellen` 935, `AO` 33, `typstage-*` rund 20, zusammen rund 1390 Dateien mit rund 1800 Importzeilen. Die Art ist fast durchweg `#import "@schule/arbeitsblatt:x.y.z": *` mit einer Handvoll `summify`, `informatik`, `mathematik`, `typstage`, `blockst`. Wegen der Pins nicht nötig (4.5).

---

## 5. Anforderungen des Universums und Prüfliste

Alle Angaben aus `typst/packages/docs/*` (Quellenliste ganz oben, heute gelesen).

### 5.1 Manifest (`typst.toml`)

| Feld | Pflicht? | Vorgabe für unsere Pakete |
|---|---|---|
| `name` | ja | `mm-…`, kebab-case, ohne „typst“, Ordner `{name}/{version}` muss passen |
| `version` | ja | `0.5.0` |
| `entrypoint` | ja | `src/lib.typ` (heute so) |
| `authors` | ja (Einreichung) | `["Alexander Schulz <@Loewe1000>"]` (Format wie bei `typstage`); Köhl nur mit Zustimmung |
| `license` | ja | SPDX, `MIT` bzw. `MIT-0` (Entscheidung 6) |
| `description` | ja | Kurz (40–60 Zeichen ideal), ohne „Typst“, ohne „Paket“, Imperativ. Heute sind sie lang (z. B. `klausurboegen` 230 Zeichen) und deutsch. Sie erscheinen in der Liste. Vorschlag: englische Kurzfassung in der `description`, deutsche Beschreibung in der README. Beispiel: „Write worksheets with tasks, solutions and variants.“ |
| `repository` | empfohlen | Monorepo-URL |
| `homepage` | optional | Handbuch-Seite, sonst weglassen |
| `keywords` | empfohlen | deutsch **und** englisch (`arbeitsblatt`, `worksheet`, `schule`, `school`, `teacher`) – hilft gegen die Suche nach Kanonischem |
| `categories` | bis 3 | Vorlagen brauchen mindestens eine: `arbeitsblatt` `office`, `layout`, `components` (so schon im Manifest); `klassenarbeit` ebenso; `flashcards` `office`; `trimino`, `typlace` `visualization`/`fun`; `abbozza` `visualization`; `physik`/`mathe` `visualization`, `components`; `typlace` `integration` (WASM) |
| `disciplines` | optional | `education`, passend `mathematics`, `physics`, `computer-science` (gültige Werte laut `DISCIPLINES.md`) |
| `compiler` | optional | `0.15.0` (so heute; prüfen, ob wirklich nötig: `bundle`-Export u. ä.) |
| `exclude` | empfohlen | `docs/`, `examples/`, `showcase/`, `scripts/`, `*.pdf`, große Bilder (nur verlinkte README-Bilder dürfen im Archiv bleiben). README und LICENSE **nicht** ausschließen. |
| `[template]` | nur für Vorlagen | `path`, `entrypoint`, `thumbnail`; bei `arbeitsblatt`, `klassenarbeit`, `flashcards` |
| `[tool.package-check]` | optional | `targets` setzen, falls HTML/Bundle-Export unterstützt wird; Lints nur mit Begründung freigeben |

### 5.2 Weitere Dateien und Regeln

| Punkt | Vorgabe | Heutiger Stand |
|---|---|---|
| `LICENSE` | Datei heißt exakt `LICENSE`, passt zum SPDX-Wert, Jahr und Autoren stimmen (`docs/licensing.md`) | **Fehlt in allen Paketen** außer `blockst`/`typstage` |
| Lizenz der Vorlage | Vorlagenverzeichnis nach Änderung frei benutzbar: `MIT-0` empfohlen (`licensing.md`) | MIT |
| `README.md` | Zweck, Beispiele mit Importen über `@preview/…`, Beispielbilder (verlinkt, im Archiv, per `exclude` aus dem Bundle), Hinweis zu Schriften; Codeblöcke werden vom Package-Check kompiliert, sonst `no-run` oder `ignore` | READMEs vorhanden, aber deutsch, kurz, mit `@schule`-Imports, ohne Bilder |
| Vorlage (`template`) | Muss ohne Änderung kompilieren, nur Paketimporte mit voller Angabe, kein relativer Import (`docs/README.md`: „Correctness“, `docs/typst.md`) | `ab.typ`, `ka.typ`, `lernkarten.typ` importieren `@schule/…` und müssen umgestellt werden |
| Thumbnail | PNG oder verlustfreies WebP, lange Kante ≥ 1080 px, ≤ 3 MiB, zeigt eine Seite **wie sie nach `typst init` aussieht**, nicht im Paket referenzieren (`manifest.md`) | `arbeitsblatt` 1416×2000 (ok), `klassenarbeit` 1191×1684 (ok), `flashcards` fehlt |
| Größe | Bundle ≤ 15 MiB, Archiv ≤ 30 MiB; keine großen oder vielen Dateien (`files.md`) | Alle Pakete weit darunter |
| Schriften | Schriftdateien in Paketen **nicht erlaubt** (`resources.md`); Hinweis auf Download in README | Keine Schriftdateien gefunden. Schriftnamen im Code, siehe F16 |
| Bilder und Pfade | Pfade sind paketlokal; Bilder, die Nutzer ersetzen sollen, als `content` entgegennehmen, nicht als Pfad-String (`resources.md`); ab Typst 0.15 gibt es den Typ `path` | Prüfen: `logo`-Parameter (`klausurboegen`, `klassenarbeit`) nehmen Inhalt (`image(...)`) entgegen, nicht Strings – laut Doku ja |
| Stil | 2 Leerzeichen, kebab-case empfohlen, öffentliche API über `lib.typ` mit Importen (`docs/typst.md`) | Teilweise snake_case (`lineare_regression`, `count_decimal_places` in `messwerttabellen`) – entfällt mit dem Paket |
| Namen und Inhalt | Sicher für den Arbeitsplatz, keine Ausnutzung des Compilers, keine Datenabflüsse | Keine Netzwerk-Zugriffe in den Fachpaketen gefunden (Prüfpunkt: `typstage` lädt Desmos/GeoGebra-Skripte im HTML-Export, dort dokumentiert) |
| Tests | Nicht im Archiv (`tips.md`: Tests nicht committen) | `tests/` zentral im Namensraum, nicht kopieren |
| Docs | PDFs/Handbücher verlinken und ausschließen (`exclude`) | Handbücher entstehen mit `schuldocs`; das Paket `schuldocs` darf nicht Abhängigkeit werden. Die Docs bleiben im Monorepo und werden per Link referenziert |
| Zuständigkeit | Updates müssen vom selben Autor stammen (`docs/README.md`, NOTE) | Einreichen immer mit dem Konto `Loewe1000` |
| Unveränderlich | Veröffentlichte Version bleibt für immer (`docs/README.md`) | Namen vorher endgültig festlegen |

### 5.3 Prüfliste je Paket (zum Abhaken)

- [ ] Name frei (Index neu laden unmittelbar vor der Einreichung) und kein offener PR mit diesem Namen
- [ ] `typst.toml` vollständig, Ordnername stimmt, SPDX gültig, `categories` ≤ 3 gültig, Vorlage hat `[template]`
- [ ] `LICENSE` vorhanden, passt zum Manifest
- [ ] `README.md` mit Beispielen über `@preview`, Bildern (verlinkt), Schriftenhinweis, Verweis auf Handbuch
- [ ] Alle Importe sind `@preview/…` mit voller Version; keine `@schule`-Reste (`grep -r "@schule"` leer)
- [ ] Keine Datei mit Schulbezug (F1–F6, F10–F14), keine privaten Namen in Beispielen
- [ ] Schriften: Standard kompiliert ohne zusätzliche Schriften (nur die mit Typst gelieferten); Hinweis bei Zusatzschriften
- [ ] `typst compile` aller Beispiele fehlerfrei, `typst init` der Vorlage fehlerfrei
- [ ] `typst-package-check` ohne Fehler
- [ ] Größe geprüft (Bundle/Archiv), `exclude` setzt Doku und Bilder aus dem Bundle
- [ ] Änderungsprotokoll angelegt, Zuordnungstabelle aktualisiert
- [ ] Freigabe von dir (nach Sichtprüfung der PR-Dateiliste)

---

## 6. Reihenfolge und Zeitplan

Zeitangaben sind Arbeitszeit, ohne Wartezeit auf die Prüfer von `typst/packages`. Die Dauer der Prüfung schwankt (Tage bis Wochen) und wird hier nicht geschätzt. Dein offener PR `typstage:0.6.0` zeigt den aktuellen Takt.

| Welle | Pakete | Warum zuerst | Arbeit | Wirkung für das Reel |
|---|---|---|---|---|
| **0 Vorbereitung** | Sicherung, Monorepo-Gerüst, Skripte (`umstellen.py`, `release.sh`, `pruefen.sh`), LICENSE-Vorlagen, Namensentscheidung, Köhl fragen | Alles Weitere hängt davon ab | 2–3 Tage | – |
| **1 (sofort)** | `mm-luecken`, `mm-sitzplan`, `mm-aufgaben`, `mm-raster` (4 Pakete) | Sichtbar, klein, kaum Abhängigkeiten. `mm-luecken` und `mm-sitzplan` liefern gute Bilder (Wörter werden zu Lücken, Sitzplan sortiert sich selbst). `mm-aufgaben` und `mm-raster` sind die Basis aller anderen. | je 1–3 Tage, zusammen ca. 1 Woche | Reels 1–3 |
| **1b (parallel)** | `mm-spickzettel`, `mm-lernkarten` | Eigenständig, ohne Umbau, hübsches Papier-Ergebnis | je 1–2 Tage | Reel „Spickzettel“, „Lernkarten“ |
| **2** | `mm-arbeitsblatt` (schlank), `mm-klausurbogen`, `mm-physik`, `mm-mathe`, `mm-informatik`, `mm-operatoren`, `mm-trimino` | Das Hauptprodukt. Erst nach Welle 1, weil davon abhängig | 3–4 Wochen | Reel „Arbeitsblatt in 5 Zeilen“ |
| **3** | `mm-klassenarbeit`, `mm-energie`, (`mm-hathi` falls geklärt) | `mm-klassenarbeit` braucht Welle 2 | 1–2 Wochen | Reel „Klassenarbeit mit Erwartungshorizont“ |
| **Später/nie** | `mm-gutachten` (nur auf Wunsch), `typstage` (läuft separat), `blockst` (läuft separat) | – | – | – |
| **Nie** | `angela`, `eduki`, `schuldocs`, `random`, `options`, `typopst`, `messwerttabellen` | Siehe Abschnitt 3 und 2.5 | – | – |

**Empfehlung für das Reel:** Welle 1 (Namen, LICENSE, README mit Bildern) genügt, um die ersten drei Folgen zu zeigen. `mm-arbeitsblatt` ist das Zugpferd, kommt aber erst mit Welle 2. Wenn eine Folge ein Arbeitsblatt zeigen soll, vorher `mm-aufgaben`, `mm-raster`, `mm-luecken` im Universum haben. Realistischer Gesamtzeitraum: 6–8 Wochen für Wellen 0–3 bei ca. 10 Stunden pro Woche, ohne Prüferzeit.

---

## 7. Risiken

| Risiko | Folge | Gegenmaßnahme |
|---|---|---|
| Prüfer lehnen `mm-aufgaben` o. Ä. als zu generisch ab | Umbenennen vor Merge, Wartezeit | Beschreibung auf Funktion fokussieren, starke Schlüsselwörter, `mm-` als „eindeutiger Teil“ im PR-Text begründen (analog zur Vorlagenregel). Notfalls B oder C. |
| Namen werden unveränderlich | Falsche Wahl ist dauerhaft | Entscheidung 1 vor Welle 1 |
| `arbeitsblatt`-Umbau ändert Verhalten | Alte Blätter sehen neu anders aus | Neuer Name, alte Versionen bleiben. Tests `v05-arbeitsblatt-*` als Regression. |
| Schriften fehlen beim Nutzer | Layout weicht ab, Fehlerwarnungen | Rückfälle auf mit Typst gelieferte Schriften, README-Hinweis |
| Zustimmung Köhl fehlt | Veröffentlichung seiner Beiträge ohne Rechte | Vor Welle 1 klären (Entscheidung 2) |
| Abbozza-Kacheln | Rechtsverstoß | `abbozza` zurückstellen bis Lizenz geklärt |
| Quelle der Wahrheit uneinheitlich (Repo 0.3.1, lokal 0.5.0, 34 uncommittete Änderungen) | Verlust von Arbeit | Zuerst sichern, nur nach deiner Freigabe committen |
| WASM in `mm-sitzplan` (`optimierer.wasm`, 96 KB, Rust-Quelle im Paket) | Prüfer verlangen Quelle/Reproduzierbarkeit | `rust/src` im Archiv lassen, Build-Anleitung in README, `target/` nicht committen |
| Die internen Namen im Fehlertext (z. B. `klausurboegen`) | Fehlermeldungen nennen alten Namen | `package-name`-Konstanten umstellen (4.1, Schritt 3) |

---

## 8. Offene Punkte (einmal gesammelt)

Bitte antworte kurz mit den Nummern (Standard in Klammern, falls du nichts sagst):

1. Namensschema A `mm-`, B `lehr-` oder C `kreide-`? (A)
2. Lukas Köhl als Mitautor: fragst du ihn, oder sollen seine Anteile ersetzt werden? (du fragst ihn)
3. `angela` und `gutachten` endgültig privat? (ja)
4. Startversion 0.1.0 oder 0.5.0? (**entschieden: 0.5.0**)
5. Monorepo oder ein Repo pro Paket? (Monorepo; neues oder umbenanntes Repo?)
6. Lizenz `MIT` und `MIT-0` für die drei Vorlagenpakete? (ja)
7. Abbozza-Kacheln: Rechte geklärt oder `abbozza` zurückstellen? (zurückstellen)
8. `blockst`, `typstage`, `brainroot` außerhalb der Familie lassen? (ja)
9. Darf ich die 34 uncommitteten Änderungen im lokalen `schule`-Klon später auf einem Arbeitszweig sichern? (Rückfrage vor jedem Commit)
