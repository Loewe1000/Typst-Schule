// mm-sitzplan: Felder in Anführungszeichen; große eigene Gewichte hebeln
// `apart` nicht aus.
// erwartet: csv-ok true
// erwartet: offen-ok true
// erwartet: hart-ok true
#import "@preview/mm-sitzplan:0.5.0": sitzordnung, wunschliste
#let l = wunschliste("\"Name\",\"Position\",\"Wunsch\"\n\"Weiß, Clara\",\"v,l\",\"Ben \"\"B.\"\" Kern\"\n\"Ben \"\"B.\"\" Kern\",,\"Weiß, Clara\"")
csv-ok #(l.students.map(s => s.name) == ("Weiß, Clara", "Ben \"B.\" Kern") and l.students.first().position == (depth: "front", side: "left") and l.students.first().wishes == ("Ben \"B.\" Kern",))

offen-ok #(wunschliste("\"A|v|B\nB||").students.len() == 2 and wunschliste("A \"Änni\"||B\nB||").students.first().name == "A \"Änni\"")

#let p = sitzordnung("11.22\n11.22", "A||B\nB||A\nC||A\nD||A", attempts: 20, weights: (fairness: 5000), constraints: (apart: (("A", "B"),)))
hart-ok #(p.geometry.seats.at(p.names.position(n => n == "A")).table != p.geometry.seats.at(p.names.position(n => n == "B")).table)
