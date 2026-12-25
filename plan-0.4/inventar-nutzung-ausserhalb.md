# Nutzung der @schule-Pakete außerhalb des Repos (Stand 2026-11-14)

Nur Aggregatzahlen, rein lesend erhoben. Quelle: Spotlight (`mdfind kMDItemFSName == "*.typ"`), 7476 .typ-Dateien außerhalb des Paket-Repos.

## 1. Datenbasis und Einschränkungen

- 7476 .typ-Dateien gefunden, davon **4643 Cloud-Platzhalter (dataless)** in MountainDuck-/SynologyDrive-/iCloud-Mounts. Diese wurden NICHT gelesen (Lesen hätte Downloads vom Schulserver erzwungen). Nur 377 Cloud-Dateien lagen lokal im Cache.
- Gelesen: 2833 lokale Dateien; davon importieren 1788 ein `@schule/`-Paket.
- "Dokumente" (Abschnitte 2-4) = 1457 Dateien mit `@schule/`-Import, ohne VS-Code-Verlauf (`Code/User/History`, 218 Snapshots), ohne Paket-Klon `Documents/GitHub/Typst-Schule` (109) und ohne Claude-Scratch (4).
- `Documents/klassenarchiv-quellen` (935 Dateien mit Import) ist vermutlich eine lokale Kopie des Cloud-Klassenarchivs (975 Platzhalter dort) – die Cloud-Bestände sind also größtenteils dieselben Dokumente, nicht zusätzliche. Mehrfachkopien zwischen den drei Cloud-Mounts sind wahrscheinlich, aber ungeprüft.
- Parameterzählung per Klammer-Parser (Top-Level-Schlüssel `name:`), keine Typst-Auswertung; Größenordnung verlässlich, Einzelwerte ±wenige.

### Fundorte

| Bereich | .typ gesamt | davon Platzhalter (ungelesen) | gelesen mit @schule-Import |
|---|---|---|---|
| Cloud:MountainDuck/Lehrer | 1513 | 1139 | 200 |
| Cloud:MountainDuck/Files | 1373 | 1372 | 1 |
| Cloud:SynologyDrive/Klassenarchiv | 975 | 972 | 2 |
| Cloud:MountainDuck/Lehrercloud | 459 | 459 | 0 |
| Documents/klassenarchiv-quellen/Mathematik | 388 | 0 | 375 |
| Cloud:MountainDuck/Lehrercrowd | 372 | 372 | 0 |
| Documents/klassenarchiv-quellen/Physik | 366 | 0 | 360 |
| Library/Application Support/Code/User | 354 | 0 | 218 |
| Documents/GitHub/eduki | 351 | 0 | 286 |
| Documents/GitHub/typstage-app | 302 | 0 | 0 |
| Documents/GitHub/Typst-Schule | 255 | 0 | 109 |
| Documents/klassenarchiv-quellen/Informatik | 161 | 0 | 154 |
| Library/Mobile Documents/iCloud~P0int~Typist/Documents | 131 | 131 | 0 |
| Documents/GitHub/schulplattform | 99 | 0 | 0 |
| Library/Application Support/Claude/scratch-workspaces | 50 | 0 | 4 |
| Documents/klassenarchiv-quellen/Seminarfach | 50 | 0 | 46 |
| Documents/GitHub/AO | 42 | 0 | 33 |
| Cloud:SynologyDrive/Systemadministration | 42 | 41 | 0 |
| Cloud:SynologyDrive/Klassenplanung | 33 | 33 | 0 |
| Cloud:SynologyDrive/Materialien | 24 | 24 | 0 |
| Cloud:SynologyDrive/Fortbildungen | 24 | 24 | 0 |
| Cloud:SynologyDrive/Projekte und Wettbewerbe | 22 | 22 | 0 |
| Documents/Frühstück/rezepte | 20 | 0 | 0 |
| Cloud:SynologyDrive/Fachleitung Informatik | 18 | 18 | 0 |
| Cloud:SynologyDrive/Leitung einer Klasse | 12 | 12 | 0 |
| Cloud:MountainDuck/Groups | 12 | 12 | 0 |
| Cloud:SynologyDrive/Arbeitskreise | 5 | 5 | 0 |
| Documents/GitHub/merici-mathe | 4 | 0 | 0 |
| Desktop | 4 | 0 | 0 |
| Documents/GitHub/nutrotto-neu | 3 | 0 | 0 |
| Cloud:MountainDuck/docker | 3 | 3 | 0 |
| Documents/GitHub/angelektron | 3 | 0 | 0 |
| Cloud:SynologyDrive/Formales - Orga | 2 | 2 | 0 |
| Cloud:SynologyDrive/Durchschauen und Einsortieren | 1 | 1 | 0 |
| papierkugeln.typ | 1 | 0 | 0 |
| Cloud:MountainDuck/Öffentliche | 1 | 1 | 0 |
| Documents/GitHub/cookidoo-einkaufsliste | 1 | 0 | 0 |

## 2. Dokumente je Paket und Version (1457 Dokumente)

| Paket | Dateien | je Version |
|---|---|---|
| arbeitsblatt | 1276 | 0.0.2: 20, 0.0.3: 13, 0.0.4: 15, 0.0.5: 26, 0.0.6: 25, 0.0.7: 1, 0.1.0: 18, 0.1.1: 38, 0.1.2: 1, 0.1.3: 9, 0.1.4: 23, 0.1.5: 32, 0.1.6: 61, 0.1.7: 55, 0.1.8: 13, 0.1.9: 15, 0.2.0: 5, 0.2.1: 108, 0.2.2: 59, 0.2.3: 17, 0.2.4: 339, 0.3.0: 10, 0.3.1: 13, 0.3.2: 313, 0.4.0: 47 |
| klassenarbeit | 98 | 0.0.3: 8, 0.0.5: 3, 0.0.6: 14, 0.0.7: 3, 0.0.8: 11, 0.1.0: 5, 0.1.1: 3, 0.1.2: 29, 0.3.0: 2, 0.3.1: 9, 0.4.0: 11 |
| typstage | 44 | 0.1.0: 1, 0.1.1: 9, 0.1.2: 4, 0.2.0: 30 |
| informatik | 36 | 0.0.1: 23, 0.0.2: 13 |
| summify | 31 | 0.0.1: 2, 0.0.2: 2, 0.0.3: 1, 0.1.0: 26 |
| random | 18 | 0.0.1: 18 |
| mathematik | 16 | 0.0.1: 4, 0.0.2: 12 |
| gutachten | 9 | 0.0.1: 3, 0.0.2: 6 |
| klausurboegen | 7 | 0.0.1: 4, 0.0.4: 1, 0.0.5: 2 |
| cheatsheets | 6 | 0.0.1: 5, 0.0.2: 1 |
| blockst | 5 | 0.0.1: 3, 0.3.0: 1, 0.4.1: 1 |
| physik | 5 | 0.0.2: 5 |
| messwerttabellen | 5 | 0.0.1: 5 |
| abbozza | 4 | 0.0.1: 4 |
| insert-a-word | 3 | 0.0.2: 1, 0.0.3: 2 |
| schuldocs | 2 | 0.2.0: 2 |
| flashcards | 1 | 0.0.1: 1 |
| energy-sketch | 1 | 0.0.2: 1 |
| operatoren | 1 | 0.0.1: 1 |
| patterns | 1 | 0.0.2: 1 |
| aufgaben | 1 | 0.1.2: 1 |

Kernaussagen:
- arbeitsblatt: 1276 Dokumente über 25 Versionen; Schwerpunkte 0.2.4 (339), 0.3.2 (313), 0.2.1 (108). Erst 47 auf 0.4.0.
- klassenarbeit: 98 Dokumente über 11 Versionen; größter Block 0.1.2 (29), 0.4.0: 11.
- aufgaben: wird in Dokumenten praktisch nie direkt importiert (1 Datei) – kommt nur über arbeitsblatt/klassenarbeit an.

### Paket-Kombinationen je Dokument

| Kombination | Dateien |
|---|---|
| arbeitsblatt | 1201 |
| klassenarbeit | 78 |
| typstage | 40 |
| arbeitsblatt+informatik | 21 |
| arbeitsblatt+summify | 15 |
| summify | 15 |
| arbeitsblatt+mathematik | 11 |
| gutachten | 9 |
| informatik+klassenarbeit | 8 |
| klassenarbeit+random | 7 |
| klausurboegen | 7 |
| cheatsheets | 6 |
| arbeitsblatt+messwerttabellen | 5 |
| arbeitsblatt+physik | 4 |
| arbeitsblatt+random | 4 |
| arbeitsblatt+blockst | 3 |
| arbeitsblatt+klassenarbeit+random | 3 |
| random | 3 |
| arbeitsblatt+mathematik+typstage | 3 |
| abbozza+klassenarbeit | 2 |
| abbozza+arbeitsblatt | 2 |
| arbeitsblatt+insert-a-word | 2 |
| blockst | 2 |
| mathematik | 1 |
| flashcards | 1 |

### Import-Stil (Import-Anweisungen)

| Stil | Anzahl |
|---|---|
| `: *` | 1474 |
| benannte Items | 95 |
| `as name` | 6 |
| ohne Items | 1 |

### Verteilung über die Jahre (mtime)

| Jahr | Dokumente |
|---|---|
| 2023 | 91 |
| 2024 | 271 |
| 2025 | 325 |
| 2026 | 770 |

Hinweis: 2026 ist durch Kopier-/Sync-Vorgänge (mtime neu gesetzt) vermutlich überhöht.

### Hauptversion × Jahr (mtime)

| Paket | Linie | 2023 | 2024 | 2025 | 2026 |
|---|---|---|---|---|---|
| arbeitsblatt | 0.0.x | 79 | 10 | 10 | 1 |
| arbeitsblatt | 0.1.x | 0 | 226 | 24 | 15 |
| arbeitsblatt | 0.2.x | 0 | 3 | 264 | 261 |
| arbeitsblatt | 0.3.x | 0 | 0 | 0 | 336 |
| arbeitsblatt | 0.4.x | 0 | 0 | 0 | 47 |
| klassenarbeit | 0.0.x | 7 | 28 | 4 | 0 |
| klassenarbeit | 0.1.x | 0 | 0 | 18 | 19 |
| klassenarbeit | 0.3.x | 0 | 0 | 0 | 11 |
| klassenarbeit | 0.4.x | 0 | 0 | 0 | 11 |
| aufgaben | 0.1.x | 0 | 0 | 0 | 1 |

## 3. Funktionen und Parameter

### Dokumentkopf `#show: X.with(...)`

| Kopf | Vorkommen |
|---|---|
| arbeitsblatt | 1204 |
| klassenarbeit | 109 |
| presentation | 43 |
| summify | 7 |
| cheatsheets | 7 |
| animation (ohne .with) | 7 |
| box | 4 |
| create-overview | 3 |
| metropolis-theme | 2 |
| zebraw (ohne .with) | 2 |
| aufgaben-titel (ohne .with) | 2 |
| university-theme | 1 |
| docs | 1 |
| columns | 1 |

### Top 50 benannte Parameter im Dokumentkopf (arbeitsblatt.with: 1204 Köpfe, klassenarbeit.with: 109 Köpfe)

| # | Kopf | Parameter | Dateien |
|---|---|---|---|
| 1 | arbeitsblatt | `class` | 1187 |
| 2 | arbeitsblatt | `title` | 1186 |
| 3 | arbeitsblatt | `font-size` | 1133 |
| 4 | arbeitsblatt | `paper` | 1128 |
| 5 | arbeitsblatt | `header-font-size` | 1063 |
| 6 | arbeitsblatt | `print` | 714 |
| 7 | arbeitsblatt | `workspaces` | 682 |
| 8 | arbeitsblatt | `loesungen` | 390 |
| 9 | arbeitsblatt | `aufgaben-shortcodes` | 253 |
| 10 | arbeitsblatt | `page-settings` | 164 |
| 11 | arbeitsblatt | `landscape` | 152 |
| 12 | arbeitsblatt | `custom-header` | 130 |
| 13 | arbeitsblatt | `varianten` | 113 |
| 14 | klassenarbeit | `title` | 108 |
| 15 | klassenarbeit | `class` | 108 |
| 16 | klassenarbeit | `teacher` | 107 |
| 17 | klassenarbeit | `date` | 107 |
| 18 | klassenarbeit | `subtitle` | 106 |
| 19 | klassenarbeit | `font-size` | 106 |
| 20 | klassenarbeit | `erwartungen` | 96 |
| 21 | klassenarbeit | `loesungen` | 93 |
| 22 | klassenarbeit | `klausurboegen` | 91 |
| 23 | klassenarbeit | `logo` | 83 |
| 24 | klassenarbeit | `stufe` | 80 |
| 25 | klassenarbeit | `table` | 68 |
| 26 | arbeitsblatt | `dateiname` | 60 |
| 27 | klassenarbeit | `print` | 44 |
| 28 | klassenarbeit | `punkte` | 39 |
| 29 | klassenarbeit | `klausurboegen-settings` | 38 |
| 30 | arbeitsblatt | `theme` | 37 |
| 31 | arbeitsblatt | `duplex` | 33 |
| 32 | klassenarbeit | `info-table` | 29 |
| 33 | arbeitsblatt | `font` | 27 |
| 34 | klassenarbeit | `aufgaben-shortcodes` | 22 |
| 35 | klassenarbeit | `ergebnisse` | 20 |
| 36 | arbeitsblatt | `title-font-size` | 19 |
| 37 | klassenarbeit | `punkte-template` | 18 |
| 38 | klassenarbeit | `dateiname` | 17 |
| 39 | arbeitsblatt | `punkte` | 13 |
| 40 | klassenarbeit | `paper` | 12 |
| 41 | klassenarbeit | `page-settings` | 12 |
| 42 | klassenarbeit | `header-font-size` | 12 |
| 43 | arbeitsblatt | `subtitle` | 12 |
| 44 | klassenarbeit | `workspaces` | 10 |
| 45 | klassenarbeit | `teilaufgabe-numbering` | 9 |
| 46 | klassenarbeit | `figure-font-size` | 9 |
| 47 | klassenarbeit | `bewertung` | 8 |
| 48 | klassenarbeit | `bogen` | 7 |
| 49 | arbeitsblatt | `teilaufgabe-numbering` | 6 |
| 50 | klassenarbeit | `name-repeat` | 4 |

Restliche Kopf-Parameter (je <= Rang 50): arbeitsblatt.width (4), arbeitsblatt.margin (4), arbeitsblatt.height (4), arbeitsblatt.materialien (3), klassenarbeit.name-field (2), klassenarbeit.duplex (2), arbeitsblatt.zweifach (2), arbeitsblatt.klausurboegen (2), arbeitsblatt.figure-font-size (2), arbeitsblatt.erwartungen (2), klassenarbeit.varianten (1), klassenarbeit.title-font-size (1), klassenarbeit.schueler (1), klassenarbeit.materialien (1), klassenarbeit.custom-header (1), arbeitsblatt.typ (1), arbeitsblatt.thema (1), arbeitsblatt.stichworte (1), arbeitsblatt.mrg (1), arbeitsblatt.jahrgang (1), arbeitsblatt.head (1), arbeitsblatt.flipped (1), arbeitsblatt.fach (1)

Sprachmix im Kopf (arbeitsblatt): englisch `class, title, font-size, paper, header-font-size, print, workspaces, page-settings, landscape, custom-header, theme, duplex, font` neben deutsch `loesungen, varianten, dateiname, punkte, materialien, erwartungen, klausurboegen, zweifach` und denglisch `aufgaben-shortcodes, teilaufgabe-numbering`.
Vereinzelte Schlüssel (`mrg, head, flipped, width, height, jahrgang, stichworte, fach, thema, typ`, je 1-4) sind vermutlich Fehlzuordnungen/Altformen und gehören in die Prüfliste der Migration.

### Benannte Parameter der Inhaltsfunktionen (Aufruf-Zählung)

| Funktion | Parameter: Anzahl Aufrufe |
|---|---|
| `aufgabe` | large: 1933, number: 1710, title: 1623, workspace: 1106, titel: 342, icon: 20, label: 6, label-ref: 4, method: 4, nummer: 2, points: 1 |
| `teilaufgabe` | workspace: 2435, item-label: 30, label-ref: 6, use: 5, label: 4 |
| `teilaufgaben` | tasks: 56, columns: 36, loesungen: 35, gutter: 14, inset: 12, align: 4, row-gutter: 2 |
| `kariert` | height: 106, rows: 100, items: 49, items-spacing: 37, width: 20, annotations: 16, cnt: 7 |
| `liniert` | rows: 163, width: 42, items-spacing: 4, items: 4, lineheight: 2 |
| `info` | title: 156, icon: 17, accent-color: 17 |
| `qrbox` | rotation: 83, width: 66 |
| `operator` | text: 41 |
| `material` | caption: 7, label: 7 |
| `luecke` | breite: 8, at: 7 |
| `lücke` | length: 4, len: 2, tight: 1 |
| `tabelle` | columns: 11, spalten: 1 |
| `kaestchen` | groesse: 3 |
| `icon` | width: 10, h: 6 |

Auffällig: `aufgabe(title:)` 1623 vs. `aufgabe(titel:)` 342, `number:` 1710 vs. `nummer:` 2; `luecke(breite:)` vs. `lücke(length:/len:)`; `tabelle(columns:)` 11 vs. `spalten:` 1.

### Funktionsaufrufe gesamt (gängige Paketnamen)

| Funktion | Aufrufe | Dateien |
|---|---|---|
| `#aufgabe(` | 2340 | 761 |
| `#teilaufgabe(` | 2480 | 425 |
| `#minipage(` | 1575 | 612 |
| `#erwartung(` | 823 | 48 |
| `#operator(` | 348 | 16 |
| `#liniert(` | 259 | 88 |
| `#kariert(` | 234 | 112 |
| `#icon-link(` | 204 | 143 |
| `#info(` | 156 | 112 |
| `#lsg(` | 127 | 30 |
| `#qrbox(` | 125 | 87 |
| `#messwerttabelle(` | 122 | 54 |
| `#icon(` | 119 | 12 |
| `#workspace(` | 118 | 16 |
| `#lücke(` | 111 | 30 |
| `#non-print-pagebreak(` | 106 | 60 |
| `#loesung(` | 85 | 12 |
| `#teilaufgaben(` | 56 | 31 |
| `#luecke(` | 32 | <9 |
| `#lueck(` | 58 | <9 |
| `#tabelle(` | 39 | 9 |
| `#kaestchen(` | 36 | <9 |
| `#aufg(` | 36 | <9 |
| `#ta(` | 22 | <9 |
| `#schreiblinien(` | 23 | <9 |
| `#print-pagebreak(` | 21 | 19 |
| `#insert-a-word(` | 26 | 21 |
| `#iaword(` | 160 | 16 |
| `#gutachten(` | 108 | 10 |
| `#summify(` | 23 | 23 |
| `#graphen(` | 32 | 19 |
| `#stickybox(` | 45 | 29 |

Zusatzzählungen: `#aufgabe[` (ohne Klammer-Argumente) 273 Aufrufe in 76 Dateien; `#material(` 11 Aufrufe/5 Dateien; `#punkte(` 11/3; `set-options(` 1/1; `#lösung(` 0; `#klausurbogen` 0.
Nicht-Paket-Funktionen (v, text, align, h, canvas, image, grid, table, qty, unit ...) sind hier weggelassen.

### Häufigste Fremdpakete in denselben Dokumenten (alle gelesenen Dateien)

| Paket | Dateien |
|---|---|
| preview/cetz | 390 |
| preview/tablex | 244 |
| preview/colorful-boxes | 210 |
| preview/cetz-plot | 55 |
| preview/unify | 55 |
| preview/blockst | 47 |
| preview/pinit | 39 |
| preview/fontawesome | 21 |
| preview/mannot | 19 |
| preview/metro | 16 |
| preview/codly | 16 |
| preview/cades | 14 |
| preview/eqalc | 13 |
| preview/tdtr | 11 |
| preview/tiptoe | 11 |

## 4. Vendorierung, Vorlagen, fest verdrahtete Parameternamen

| Ort | Befund |
|---|---|
| `~/Documents/GitHub/Typst-Schule` | Zweiter Klon desselben GitHub-Repos (gleiche origin wie das Paket-Repo), letzter Commit 2026-08-16, also hinter dem Arbeitsstand; 23 arbeitsblatt-, 12 klassenarbeit-, 8 aufgaben-Versionen; 109 .typ mit @schule-Import |
| iCloud `Typist/Documents/LocalPackages/schule` | Vendorierte Kopie für die iPad-App Typist: 71 typst.toml, u. a. arbeitsblatt 21 Versionen, klassenarbeit 11, aufgaben 7, summify 4 (Platzhalter, nicht gelesen) – muss bei neuen Versionen nachgezogen werden |
| `~/Documents/GitHub/eduki` | 286 .typ mit Import (279 arbeitsblatt); zusätzlich Versions-Pins in 8 `material.toml`, 2 json, 1 py, 2 md (arbeitsblatt 0.4.0/0.3.2, informatik 0.0.1, blockst 0.3.0/0.4.1, eduki 0.1.0) |
| `~/Documents/GitHub/typstage-app` | 1 Swift-Test und 1 Rust-Datei verdrahten `@schule/typstage:0.2.0`; `Vendor/` enthält nur Typst-Upstream, keine @schule-Pakete |
| `~/Documents/GitHub/AO` | 33 .typ mit Import; `AGENTS.md` nennt arbeitsblatt 0.2.4 und summify 0.1.0 (Agenten-Anleitung mit festen Namen) |
| `~/Documents/GitHub/schulplattform` | Treffer auf `@schule/` sind ein npm-Scope (854 ts/tsx), keine Typst-Pakete |
| VS Code | `Code/User/snippets` existiert, enthält keine @schule-Verweise; `Code/User/History` 354 .typ-Snapshots (218 mit Import) – irrelevant für Migration |
| Raycast/espanso/Zed/nvim/Cursor, `~/.claude/skills` | keine Treffer bzw. nicht vorhanden |

## 5. Folgerungen für die Migration (aus den Zahlen)

- Bestandsdokumente pinnen Versionen exakt; alte Versionen müssen im Repo liegen bleiben, dann bricht nichts. Umbenennungen betreffen nur Dokumente, die aktiv auf 0.4.x gehoben werden.
- Ein Codemod lohnt sich: ca. 1200 arbeitsblatt-Köpfe und 109 klassenarbeit-Köpfe mit sehr einheitlichem Parametersatz (die oberen 9 Schlüssel decken fast alles ab).
- Höchste Umbenennungskosten: `class`, `title`, `font-size`, `paper`, `header-font-size`, `print`, `workspaces`, `loesungen`, `aufgaben-shortcodes` (Kopf) sowie `aufgabe(large, number, title, workspace)` und `teilaufgabe(workspace)` (zusammen > 9000 Aufrufstellen).
- 0.4.0 ist bereits in 47 (arbeitsblatt) bzw. 11 (klassenarbeit) Dokumenten im Einsatz – Umbenennungen innerhalb 0.4.x brauchen Alias/Deprecation oder eine neue Minor-Linie.
