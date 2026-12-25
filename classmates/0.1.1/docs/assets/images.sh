#!/bin/bash
# Erzeugt die Bilder des Handbuchs und des README aus images.typ neu.
cd "$(dirname "$0")"
typst compile images.typ "tmp-{p}.png" --ppi 200 --root ../..
names=(hairstyles extras styles scene ages expressions)
for i in "${!names[@]}"; do mv "tmp-$((i + 1)).png" "${names[$i]}.png"; done
