// Thema "heft", Lückenblatt: nur die `blank`-Stellen verschwinden.
// erwartet: Titel heft
// erwartet: Verschachtelt
// erwartet: Abschnitt
// nicht: 1\.1
// erwartet: Zelle ohne Überschrift
// nicht: Geheimnis
// nicht: Inhalt zu lang
#import "bogen/themenbogen.typ": bogen

#bogen("heft", answers: false)
