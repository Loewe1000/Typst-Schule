// mm-luecken 0.5.0: Ein Lückentext im Lückentext: Jedes Wort steht in der
// Wortbank seines Blocks, Nummern und Lösung des äußeren gelten danach weiter.
// erwartet: (eins \(1\) drei \(2\)|drei \(2\) eins \(1\))
// erwartet: 2 drei
// nicht: zwei \(
// nicht: B zwei
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#set page(width: 14cm, height: auto)
#insert-a-word(solutions: true, numbered: true)[
  A #iaword[eins]

  #insert-a-word(solutions: false)[B #iaword[zwei]]

  C #iaword[drei]
]
