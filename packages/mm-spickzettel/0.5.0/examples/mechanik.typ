// Beispiel: Zusammenfassung zur Mechanik auf A3 quer.
// Mehrere Zellen stehen einfach untereinander in der Themenbox; Anordnungen
// wie `cell-rows` sind nur nötig, wenn Linien oder feste Höhen gewünscht sind.
#import "@preview/mm-spickzettel:0.5.0": *

#set text(lang: "de")

#show: summify.with(
  title: [Physik – Mechanik],
  // visible: false,   // Lernmodus: Inhalte der Zellen ausblenden
)

#below(ratios: (3fr, 2fr))[
  #beside(ratios: (2fr, 1fr))[
    #topic(title: [Kinematik])[
      #section[Gleichförmige Bewegung]
      #cell[$s = v dot t$]
      #section[Gleichmäßig beschleunigte Bewegung]
      #cell-columns(height: auto)[
        #cell(title: [Weg], align: center)[$s = 1/2 a t^2$]
      ][
        #cell(title: [Geschwindigkeit], align: center)[$v = a dot t$]
      ]
    ]
  ][
    #topic(title: [Dynamik], accent: rgb("#2563eb"))[
      #cell(title: [Trägheitsprinzip])[Ohne Kraft keine Beschleunigung.]
      #cell(title: [Grundgesetz], align: center)[$F = m dot a$]
      #cell(title: [Wechselwirkung])[Actio = Reactio]
    ]
  ]
][
  #beside[
    #topic(title: [Arbeit])[
      #cell(title: [Definition])[$W = F dot s dot cos(alpha)$]
    ]
  ][
    #topic(title: [Energie])[
      #cell-rows[
        #cell(title: [kinetisch])[$E_"kin" = 1/2 m v^2$]
      ][
        #cell(title: [potenziell])[$E_"pot" = m g h$]
      ]
    ]
  ][
    #topic(title: [Impuls])[
      #cell(title: [Definition])[$p = m dot v$]
    ]
  ]
]
