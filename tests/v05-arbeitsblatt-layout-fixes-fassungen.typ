// arbeitsblatt 0.5.0: `layout-fixes` gilt in der Vorschau aller Fassungen nur für die eigene.
// erwartet: mit: true
// erwartet: ohne: false
#import "@schule/arbeitsblatt:0.5.0": *
#import "/arbeitsblatt/0.5.0/src/internal.typ": layout-fixes-state
#show: arbeitsblatt.with(
  title: "Fassungen",
  class: "X",
  variants: ("solutions", "digital"),
  preview-variant: "all",
  variant-overrides: (solutions: (layout-fixes: true), digital: (layout-fixes: false)),
)

#context if has-solutions() [mit: #layout-fixes-state.get()] else [ohne: #layout-fixes-state.get()]
