# Drachengame

## Ziel und Grenzen
Spielbarer Third-Person-Prototyp für Android. Im Mittelpunkt stehen das Erkunden eines Hofs und der nahtlose Wechsel zwischen draußen und drinnen. Mobiler Bedienkomfort und flüssige Darstellung haben Vorrang. Langfristiges Spielziel und weitere Mechaniken sind offen.

## Mobile-Grafik
[Issue #11](https://github.com/JulianLeQuack/drachengame/issues/11) legt Godot Mobile mit Vulkan für Android 8+ und Vulkan 1.1 als Mindestziel fest. Das S25 soll 60 FPS erreichen. Für schwächere Geräte gibt es die Stufe Niedrig. Die statische Beleuchtung wird vorab berechnet. Die Messung im Spiel entscheidet über die tatsächliche Leistung (A43–A53).

## Bestehende Entscheidungen
- Ursprünglich Godot 4.4.1 mit Compatibility-Renderer und prozeduralen Low-Poly-Formen für mobile Geräte. Touch-Joystick und Wischkamera, Desktop-Eingaben zum Testen ([PR 1](https://github.com/JulianLeQuack/drachengame/pull/1)).
- Ursprünglich drei Häuser, zwei begehbar. Hof, Häuser und Figur wurden in [PR 3](https://github.com/JulianLeQuack/drachengame/pull/3) verfeinert.
- Julian hat für die Spielfigur in [PR #14](https://github.com/JulianLeQuack/drachengame/pull/14) das reale Vorbild „Drachenlord“ freigegeben. Auf Julians Wunsch sind nur diese STL und ihre optimierte GLB-Fassung von der Lizenzprüfung ausgenommen. Die Lizenz bleibt ungeklärt.
- Öffentliche Debug-APK für Gerätetests nach jedem erfolgreichen PR-Merge in main mit bestandenem Release-Build ([PR 7](https://github.com/JulianLeQuack/drachengame/pull/7)). Der öffentliche Testschlüssel ist für Produktionssignaturen ungeeignet.

- [Issue #9](https://github.com/JulianLeQuack/drachengame/issues/9) erweitert den fiktiven Hof auf vier Häuser bei 40 × 40 m. Zwei bleiben begehbar. Die Figur und Hausmodelle nutzen angepasste freie glTF-Dateien. Gemeinsame Materialien, einfache Kollisionen und Bewegung ohne Skelett sparen Rechenleistung auf Android. [Modellnachweise](assets/LICENSES.md)

- [Issue #10](https://github.com/JulianLeQuack/drachengame/issues/10) führt die Axt ausschließlich für Übungsziele ein. Automatisches Aufheben hält die Touch-Steuerung bei zwei Aktionstasten.

[Spec und Kriterien A1–A42](SPEC.md) gelten weiter. Neue dauerhafte Entscheidungen hier mit Grund und Issue-Link ergänzen.
