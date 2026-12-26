// Was keine Einheit ist, steht als Text hinter der Zahl, statt zu verschwinden.
// erwartet: A 24.*Stück B 8.*Uhr C 5.*€ D 20.*°C E 5.*Personen/km2? F 5.*N.?m
#import "@schule/arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T])
A #qty("24", "Stück") B #qty[8][Uhr] C #qty("5", "€") D #qty("20", "°C") E #qty("5", "Personen/km", per: "\\/") F #qty("5", "N*m")

I #qty("5", "m/s^2", per: "power")
