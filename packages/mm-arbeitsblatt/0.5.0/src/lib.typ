// Einstiegsdatei von mm-arbeitsblatt 0.5.0. Alles wird namentlich
// gebunden; ein Dokument schreibt `#import "@preview/mm-arbeitsblatt:0.5.0": *`.
//
// Die Bausteine heißen deutsch (`arbeitsblatt`, `aufgabe`, `luecke` …), alles
// in den Klammern und alle Aktionen, Abfragen und Helfer sind englisch

// ── Eigenes ──────────────────────────────────────────────────────────────────
#import "worksheet.typ": arbeitsblatt, arbeitsblatt-einzeln
#import "helpers.typ": (
  ankreuzfeld, ankreuztabelle, canvas, conditional-pagebreak, icon-link, lsg, luecke, minipage, num, qr-box, qr-code, qty, tabelle, unit,
  workspace,
)
#import "callouts.typ": (
  abstract, conclusion, danger, error, example, experiment, goal, idea, info, memo, notify, question, success, tip,
  warning,
)
#import "themes.typ": themes
#import "internal.typ": callout-style, subject-accents, subject-names
// Keine zugesicherte Schnittstelle; Dokumente benutzen das Modul nicht.
// klassenarbeit liest hier Scope, Theme und Parametertabelle (Kopf von internal.typ).
#import "internal.typ"

// ── Die acht Fremdnamen ───────────────────────
// `canvas`, `qty`, `num`, `unit` sind eigene Wrapper unter dem Fremdnamen.
#import "@preview/cetz:0.4.2": draw
#import "@preview/cetz-plot:0.1.3": plot
#import "@preview/colorful-boxes:1.4.3": stickybox
#import "@preview/fontawesome:0.6.0": fa-icon

// ── Aus den Schwesterpaketen weitergereicht (mm-aufgaben, mm-raster, mm-luecken) ──────────────────────────────────
#import "@preview/mm-aufgaben:0.5.0": (
  aufgabe, erwartung, format-points, get-points, has-solutions, is-print, loesung, material, reset-tasks, set-options,
  show-expectations, show-materials, show-points-table, show-solutions, teilaufgabe, teilaufgaben,
)
#import "@preview/mm-raster:0.5.0": flex-area, is-flex-area, kariert, liniert
#import "@preview/mm-luecken:0.5.0": iaword, insert-a-word, reset-iaword

// ── Alte Funktionsnamen: brechen mit „heißt jetzt" ab ────────────────────────
#import "removed.typ": c_canvas, loesungsmodus, lücke, non-print-pagebreak, print-pagebreak, qrbox, tasks
// Stubs der Schwesterpakete, deren alte Namen mm-arbeitsblatt (als arbeitsblatt) bis 0.4.0 weiterreichte.
#import "@preview/mm-aufgaben:0.5.0": (
  format-punkte, get-punkte-anzeige, get-punkte-position, reset-aufgaben, show-bewertung, show-erwartungen,
  show-loesung, show-loesung-inline, show-loesungen, show-material, show-materialien, show-offene-loesungen,
)
#import "@preview/mm-raster:0.5.0": flex-feld, ist-flex-feld
#import "@preview/mm-luecken:0.5.0": iaword-neu
