// Schwarz-Weiß-Modus im Thema "classic-legacy": Thema, Akzente und alles Farbige im Inhalt werden grau.
// grau: ja
// erwartet: Titel classic-legacy
// erwartet: Stützvektor
// nicht: Inhalt zu lang
#import "bogen/themenbogen.typ": bogen
#import "bogen/bunt.typ": bunt

#bogen("classic-legacy", monochrome: true)
#bunt("classic-legacy", monochrome: true)
