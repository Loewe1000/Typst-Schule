// arbeitsblatt 0.5.0: `layout-fixes` gilt in der Vorschau aller Fassungen nur für die eigene.
// erwartet: mit: true
// erwartet: ohne: false
#import "@preview/mm-arbeitsblatt:0.5.0": *
#import "@preview/mm-arbeitsblatt:0.5.0" as worksheet-package
#show: arbeitsblatt.with(
  title: "Fassungen",
  class: "X",
  variants: ("solutions", "digital"),
  preview-variant: "all",
  variant-overrides: (solutions: (layout-fixes: true), digital: (layout-fixes: false)),
)

#context if has-solutions() [mit: #worksheet-package.internal.layout-fixes-state.get()] else [ohne: #worksheet-package.internal.layout-fixes-state.get()]
