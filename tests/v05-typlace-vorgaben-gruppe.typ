// typlace: `apart` und `together` gelten bei mehr als zwei Namen für jedes
// Paar; eingehaltene Verneinungen zählen als erfüllte Positionswünsche;
// Listen ohne `position` gehen auch mit der Typst-Fassung.
// erwartet: getrennt-ok true
// erwartet: zusammen-ok true
// erwartet: position-ok true
// erwartet: Positionswünsche 2 von 3 erfüllt
// erwartet: kurz-ok true
// erwartet: gewichte-ok true
#import "@schule/typlace:0.5.0": seating-report, sitzordnung
#let layout = "11.22.33\n11.22.33\n...PP..."
#let liste = "A||B|C\nB||A|C\nC||A|B\nD||\nE||\nF||"
#let tisch(plan, name) = plan.geometry.seats.at(plan.names.position(n => n == name)).table
#let p = sitzordnung(layout, liste, attempts: 20, constraints: (apart: (("A", "B", "C"),), together: (("D", "E", "F"),)))

getrennt-ok #(("A", "B", "C").map(n => tisch(p, n)).dedup().len() == 3)

zusammen-ok #(("D", "E", "F").map(n => tisch(p, n)).dedup().len() == 1)

// Eine Tischreihe: alles liegt in der Mitte, „vorne" gibt es nicht
#let q = sitzordnung("11.22\n11.22", "A|!v|\nB|nicht hinten|\nC|v|", attempts: 5)

position-ok #(q.statistics.position-fulfilled == 2 and q.statistics.position-total == 3)
#seating-report(q, details: false)

#let kurz = (students: ((name: "A", wishes: ("B",)), (name: "B")))

kurz-ok #(sitzordnung("TT", kurz, engine: "typst", attempts: 1).names.sorted() == ("A", "B"))

// Weitere Stufen, die der dritten gleichen, rechnen beide Fassungen gleich
#let g(e) = sitzordnung("11111", "A||B|C|D|E\nB||\nC||\nD||\nE||", weights: (tiers: (1.0, 0.5, 0.2, 0.2)), attempts: 1, engine: e).points

gewichte-ok #(g("wasm") == g("typst"))
