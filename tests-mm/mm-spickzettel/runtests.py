#!/usr/bin/env python3
"""Regressionstests für mm-spickzettel.

Kompiliert jede `*.typ`-Datei in diesem Ordner (Wurzel `/`) und prüft:
  // erwartet: <Regex>   steht im PDF-Text
  // nicht: <Regex>      steht nicht im PDF-Text
  // flaechen: <Zahl>    so viele Flächen und Linien zeichnet das PDF mindestens (ohne Schrift)
  // grau: ja            die Seite enthält kein buntes Pixel
  // fehler: <Text>      Kompilieren muss mit genau diesem Text in der Meldung scheitern
Außerdem darf Typst nicht melden, dass das Dokument nicht zur Ruhe kommt.
Verwendung: python3 runtests.py [Teil des Dateinamens]
"""
import re, subprocess, sys, tempfile, pathlib, concurrent.futures

here = pathlib.Path(__file__).resolve().parent
muster = sys.argv[1] if len(sys.argv) > 1 else ""
dateien = sorted(p for p in here.glob("*.typ") if muster in p.name)

def pruefe(datei):
    quelle = datei.read_text()
    with tempfile.TemporaryDirectory() as tmp:
        pdf = pathlib.Path(tmp) / "t.pdf"
        r = subprocess.run(["typst", "compile", "--root", "/", str(datei), str(pdf)],
                           capture_output=True, text=True)
        ausgabe = r.stdout + r.stderr
        probleme = []
        fehler = re.findall(r"^// fehler: (.*)$", quelle, re.M)
        if fehler:
            if r.returncode == 0:
                probleme.append("kompiliert, erwartet war der Fehler: " + fehler[0])
            elif fehler[0] not in ausgabe:
                erste = next((z for z in ausgabe.splitlines() if z.startswith("error")), "")
                probleme.append("falscher Fehler: " + erste)
        elif r.returncode != 0:
            erste = next((z for z in ausgabe.splitlines() if z.startswith("error")), ausgabe[:200])
            probleme.append(erste)
        else:
            if "did not converge" in ausgabe:
                probleme.append("Zustände kommen nicht zur Ruhe (did not converge)")
            text = subprocess.run(["pdftotext", "-layout", str(pdf), "-"],
                                  capture_output=True, text=True).stdout
            text = re.sub(r"\s+", " ", text)
            for m in re.findall(r"^// erwartet: (.*)$", quelle, re.M):
                if not re.search(m, text):
                    probleme.append("fehlt: " + m)
            for m in re.findall(r"^// nicht: (.*)$", quelle, re.M):
                if re.search(m, text):
                    probleme.append("unerwartet: " + m)
            for m in re.findall(r"^// flaechen: (\d+)$", quelle, re.M):
                svg = pathlib.Path(tmp) / "t.svg"
                subprocess.run(["pdftocairo", "-svg", str(pdf), str(svg)], capture_output=True)
                zahl = svg.read_text().split("</defs>")[-1].count("<path")
                if zahl < int(m):
                    probleme.append(f"nur {zahl} Flächen und Linien, erwartet mindestens {m}")
            if re.search(r"^// grau: ja$", quelle, re.M):
                bild = subprocess.run(["pdftoppm", "-r", "60", str(pdf)], capture_output=True).stdout
                bunt = 0
                while bild:  # Seite für Seite, sie dürfen verschieden groß sein
                    kopf = re.match(rb"P6\s+(\d+)\s+(\d+)\s+255\s", bild)
                    ende = kopf.end() + 3 * int(kopf[1]) * int(kopf[2])
                    punkte, bild = bild[kopf.end():ende], bild[ende:]
                    bunt += sum(1 for r, g, b in zip(punkte[::3], punkte[1::3], punkte[2::3]) if max(r, g, b) - min(r, g, b) > 8)
                if bunt:
                    probleme.append(f"{bunt} bunte Pixel im Schwarz-Weiß-Modus")
        return datei.stem, probleme

ok = fehl = 0
with concurrent.futures.ThreadPoolExecutor(4) as ex:
    for name, probleme in ex.map(pruefe, dateien):
        if probleme:
            fehl += 1
            print("FEHL ", name)
            for p in probleme:
                print("       ", p)
        else:
            ok += 1
            print("ok   ", name)
print(f"\n{ok} bestanden, {fehl} fehlgeschlagen")
sys.exit(1 if fehl else 0)
