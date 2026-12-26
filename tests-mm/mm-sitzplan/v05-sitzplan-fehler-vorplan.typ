// mm-sitzplan: ein Vorplan in fremdem Aufbau wird gemeldet, nicht übergangen.
// fehler: mm-sitzplan.sitzordnung: `previous` erwartet den Inhalt von `seating-result`
#import "@preview/mm-sitzplan:0.5.0": sitzordnung
#sitzordnung("TT", "A||B\nB||", previous: (schueler: (:))).points
