// typlace 0.5.0: Gewicht `near` – Wunschperson über eine Person hinweg.
// Bringt nur Bonuspunkte, zählt nicht als erfüllt; Plugin und Typst-
// Referenz rechnen damit gleich; ohne `near` bleibt alles wie vorher.
// erwartet: beziehung-ok true
// erwartet: bonus-ok true
// erwartet: aus-ok true
// erwartet: motoren-ok true
// erwartet: Über eine Person hinweg
// erwartet: C \(nah\)
#import "@preview/mm-sitzplan:0.5.0": seating-report, sitzordnung

#let reihe = "11111\n..P.."
#let fest = (constraints: (fixed: (A: 0, B: 1, C: 2, D: 3, E: 4)))
#let wishes = "A||C|E\nB||A\nC||\nD||\nE||"
#let mit = sitzordnung(reihe, wishes, weights: (table: 0.0, near: 0.5), attempts: 1, ..fest)
#let ohne = sitzordnung(reihe, wishes, weights: (table: 0.0), attempts: 1, ..fest)

#let rel = mit.geometry.relations.at(0)
beziehung-ok #(rel.at(1) == "adjacent" and rel.at(2) == "near" and rel.at(4) == "table")
// A: C sitzt einen Platz weiter (Bonus), E am Reihenende (nichts)
#let a = mit.details.at(0)
bonus-ok #(a.fulfilled == () and a.near.map(e => e.student) == (2,) and a.points > ohne.details.at(0).points)
aus-ok #(ohne.details.all(d => d.near == ()) and ohne.statistics.unfulfilled == mit.statistics.unfulfilled)

#let layout = "111.22222\n.........\n333.44444\n....PP..."
#let viele = "A||B|C\nB||A|D\nC||A|B\nD||B|A\nE||F|A\nF||E|B\nG||H|A\nH||G|B\nI||J|K\nJ||I|K\nK||I|J\nL||K|A\n"
#let basis = (weights: (table: 0.0, fairness: 10.0, near: 0.3), attempts: 3, seed: 7, nobody-empty: true)
#let w = sitzordnung(layout, viele, ..basis)
#let t = sitzordnung(layout, viele, engine: "typst", ..basis)
motoren-ok #(w.assignment == t.assignment and w.points == t.points)

#seating-report(mit)
