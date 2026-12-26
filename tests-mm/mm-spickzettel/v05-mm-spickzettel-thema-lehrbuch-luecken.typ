// Thema "lehrbuch", Lückenblatt: nur die `blank`-Stellen verschwinden.
// erwartet: Titel lehrbuch
// erwartet: Verschachtelt
// erwartet: Abschnitt
// erwartet: 1 Raster
// erwartet: 1\.1 Eins
// erwartet: 2\.2 Abschnitt
// erwartet: 3 Flach
// erwartet: 4\.1 Kopf
// erwartet: Zelle ohne Überschrift
// nicht: Geheimnis
// nicht: Inhalt zu lang
#import "bogen/themenbogen.typ": bogen

#bogen("lehrbuch", answers: false)
