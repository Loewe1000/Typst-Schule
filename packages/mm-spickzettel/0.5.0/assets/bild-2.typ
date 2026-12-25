#set page(fill: white)
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Physik – Mechanik], paper: "a6", theme: "modern-blue", visible: false)

#beside[
  #topic(title: [Kinematik])[
    #cell-rows[
      #cell(title: [Gleichförmige Bewegung])[$s = v dot t$]
    ][
      #cell(title: [Beschleunigte Bewegung])[$v = a dot t$]
    ]
  ]
][
  #topic(title: [Dynamik])[
    #cell-rows[
      #cell(title: [Kraft])[$F = m dot a$]
    ][
      #cell(title: [Impuls])[$p = m dot v$]
    ]
  ]
]
