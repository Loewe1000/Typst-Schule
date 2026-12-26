// mm-sitzplan: ein Name in Wünschen und Ablehnungen wird nie still einem anderen
// Kind zugeordnet. Vorname und Abkürzung mit Punkt gelten nur, wenn sie zu
// genau einem Kind passen; alles andere steht in den Hinweisen.
// erwartet: abkuerzung-ok true
// erwartet: vorname-ok true
// erwartet: exakt-ok true
// erwartet: fremde-ok true
// erwartet: mehrdeutig-ok true
// erwartet: meldung-ok true
// erwartet: quermitte-ok true
#import "@preview/mm-sitzplan:0.5.0": wunschliste
#let klasse = "Anna Meier||@\nBen Fischer||\nClara Weiß||\nClara Voss||\nJan-Luca Kern||\nEva Zimmermann||\nAnna-Maria Roth||\nMax L.||"
#let lies(eintrag) = wunschliste(klasse.replace("@", eintrag), strict: false)
#let wunsch(eintrag) = lies(eintrag).students.first().wishes
#let nein(eintrag) = lies("!" + eintrag).students.first().rejections


abkuerzung-ok #(wunsch("Clara W.") == ("Clara Weiß",) and wunsch("clara v") == ("Clara Voss",) and wunsch("Max Lang") == ("Max L.",))

vorname-ok #(wunsch("Ben") == ("Ben Fischer",) and wunsch("Eva") == ("Eva Zimmermann",))

exakt-ok #(wunsch("clara  weiß") == ("Clara Weiß",))
// Ben Müller, Eva Zimmer, Jan und Anna-Lena gibt es nicht

fremde-ok #(("Ben Müller", "Eva Zimmer", "Jan", "Anna-Lena", "Clara Z.", "Weiß").all(n => wunsch(n) == () and nein(n) == ()))

mehrdeutig-ok #(wunsch("Clara") == () and lies("Clara").notes.first().contains("Clara Weiß und Clara Voss"))

meldung-ok #(lies("Ben Müller").notes.first().contains("„Ben Müller“ (Wunsch von Anna Meier, ähnlich: Ben Fischer)"))

quermitte-ok #(wunschliste("A|vorne Mitte quer|B\nB||").students.first().position == (depth: "front", side: "middle"))
