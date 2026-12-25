// mm-informatik 0.5.0: alte Aufrufform caesar(key: 3)("abc").
// fehler: mm-informatik.caesar: der Text fehlt – `caesar("abc", key: 3)` schreiben; die Schlüsseltabelle setzt `caesar-table(key: 3)`
#import "@preview/mm-informatik:0.5.0": *
#caesar(key: 3)("abc")
