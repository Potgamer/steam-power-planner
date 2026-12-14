# Steam Power Planner 0.1.8 (Beta)

Öffentliche Beta des Stromnetz- und Dampfrechners für Factorio 2.1.

## Installation

1. Die ZIP-Datei unverändert in den Factorio-Modordner kopieren.
2. Factorio starten und **Dampf-Leistungsrechner** aktivieren.
3. Einen Strommast anklicken und in der Stromübersicht rechts **Dampfrechner** wählen.

Der kleine Button bleibt an der Stromübersicht. Der Rechner selbst öffnet sich als zentriertes, verschiebbares Fenster mit Scrollbereich, damit er auch bei kleinen Auflösungen vollständig bedienbar bleibt.

## Enthalten

- aktueller Verbrauch aus der Stromnetzstatistik
- Durchschnitt der letzten 10 Minuten
- höchste gemessene Leistung der letzten 10 Minuten
- theoretische Volllast aller erkannten elektrischen Verbraucher
- Dampfmenge pro Minute
- Vorrat für frei wählbare Zeit und Sicherheitsreserve
- Anzahl Lagertanks, Zugladungen und Dampfturbinen
- Unterstützung von Modul- und Beacon-Verbrauchseffekten, soweit die Runtime-API sie für die Entität liefert
- Factorio-2.1-Volllastberechnung über `LuaEntityPrototype.get_max_energy_usage(quality)`
- Plausibilitätsuntergrenze: Volllast kann nie kleiner als aktuelle, durchschnittliche oder gemessene Spitzenlast sein
- Eigene Turbinenplanung für aktuelle Last, Durchschnitt, Median, gemessene Spitze und theoretische Volllast
- Automatische Zählung passender Generatoren im aktiven Netz sowie Reserve-/Fehlmengenbilanz
- Eindeutiges Zahlenformat mit Leerzeichen als Tausendertrennung und Komma als Dezimaltrennung
- Kompaktes, verschiebbares Rechnerfenster mit auflösungsabhängiger Höhe und Scrollbereich

## Sprachen / Languages

- Deutsch (`de`)
- English (`en`)
- 中文（简体）(`zh-CN`)
- Español (`es-ES`)
- العربية (`ar`)
- Français (`fr`)
- Português do Brasil (`pt-BR`)
- Bahasa Indonesia (`id`)
- Русский (`ru`)
- 日本語 (`ja`)

## Annahmen und Grenzen

- Zielversion ist Factorio 2.1. Die Benutzeroberfläche und Berechnungen wurden vom Nutzer mit Version 0.1.6 in Factorio getestet. Version 0.1.8 ergänzt zehn Sprachpakete; ein automatisierter Spieltest wurde nicht durchgeführt.
- Die theoretische Volllast wird beim Öffnen beziehungsweise über **Neu analysieren** berechnet. Auf sehr großen Oberflächen kann diese Analyse kurz ruckeln, weil die MVP-Version die Entitäten der Oberfläche durchsucht.
- Akkumulatorladung ist von der theoretischen Verbraucherlast ausgeschlossen.
- Der Rechner nutzt standardmäßig 97 kJ pro Einheit 500-°C-Dampf und 5,82 MW pro Dampfturbine. Beide Werte sind im Fenster änderbar.
- Mod-Gebäude mit ungewöhnlicher oder skriptgesteuerter Energieaufnahme können als unsicher gemeldet werden.
- Wenn ein Mod-Verbraucher keinen auswertbaren Maximalwert liefert, wird mindestens die höchste gemessene Netzlast als Untergrenze verwendet.
- Über geschlossene Stromschalter verbundene Teilnetze werden über das Factorio-2.1-Stromnetzobjekt gemeinsam betrachtet. Ein durch einen offenen Stromschalter getrenntes Netz wird separat analysiert.
