// Schwarz-Weiß-Modus im Thema "heft": Thema, Akzente und alles Farbige im Inhalt werden grau.
// grau: ja
// erwartet: Titel heft
// erwartet: Stützvektor
// nicht: Inhalt zu lang
#import "bogen/themenbogen.typ": bogen
#import "bogen/bunt.typ": bunt

#bogen("heft", monochrome: true)
#bunt("heft", monochrome: true)
