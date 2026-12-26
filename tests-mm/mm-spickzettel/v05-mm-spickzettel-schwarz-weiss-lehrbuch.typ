// Schwarz-Weiß-Modus im Thema "lehrbuch": Thema, Akzente und alles Farbige im Inhalt werden grau.
// grau: ja
// erwartet: Titel lehrbuch
// erwartet: Stützvektor
// nicht: Inhalt zu lang
#import "bogen/themenbogen.typ": bogen
#import "bogen/bunt.typ": bunt

#bogen("lehrbuch", monochrome: true)
#bunt("lehrbuch", monochrome: true)
