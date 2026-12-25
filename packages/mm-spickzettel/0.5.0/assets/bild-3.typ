#set page(fill: white)
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Physik – Mechanik], paper: "a4", theme: "warm-sunset")

#below(ratios: (3fr, 2fr))[
  #beside(ratios: (2fr, 1fr))[
    #topic(title: [Kinematik])[
      #section[Gleichmäßig beschleunigte Bewegung]
      #cell-columns[
        #cell(title: [Weg], align: center)[$s = 1/2 a t^2$]
      ][
        #cell(title: [Geschwindigkeit], align: center)[$v = a dot t$]
      ]
    ]
  ][
    #topic(title: [Newton])[
      #cell-rows[
        #cell[Ohne Kraft keine Beschleunigung]
      ][
        #cell[$F = m dot a$]
      ][
        #cell[Actio = Reactio]
      ]
    ]
  ]
][
  #beside[
    #topic(title: [Arbeit])[
      #cell(title: [Definition])[$W = F dot s$]
    ]
  ][
    #topic(title: [Energie])[
      #cell-rows[
        #cell(title: [kinetisch])[$E_"kin" = 1/2 m v^2$]
      ][
        #cell(title: [Lage])[$E_"pot" = m g h$]
      ]
    ]
  ]
]
