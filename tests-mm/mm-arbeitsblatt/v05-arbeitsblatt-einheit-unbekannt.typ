// Was keine Einheit ist, steht als Text hinter der Zahl, statt zu verschwinden.
// erwartet: A 24.*Stück B 8.*Uhr C 5.*€
// erwartet: 3.*Bit F 2.*Schülerinnen und Schüler G 5.*m/s2 H 5.*kg.*m/s2
// erwartet: ct
// erwartet: kWh
#import "@preview/mm-arbeitsblatt:0.5.0": *
#show: arbeitsblatt.with(title: [T])
A #qty("24", "Stück") B #qty[8][Uhr] C #qty("5", "€") D #unit("ct/kWh") E #qty("3", "Bit")
F #qty("2", "Schülerinnen und Schüler") G #qty("5", "m/s^2", per: "symbol") H #qty("5", "kg*m/s^2", per: "symbol")
I #qty("5", "m/s^2", per: "power")
