# Drachengame

## Ziel und Grenzen
Spielbarer Third-Person-Prototyp für Android. Im Mittelpunkt stehen das Erkunden eines Hofs und der nahtlose Wechsel zwischen draußen und drinnen. Mobiler Bedienkomfort und flüssige Darstellung haben Vorrang. Langfristiges Spielziel und weitere Mechaniken sind offen.

## Bestehende Entscheidungen
- Godot 4.4.1 mit Compatibility-Renderer und prozeduralen Low-Poly-Formen für mobile Geräte. Touch-Joystick und Wischkamera, Desktop-Eingaben zum Testen ([PR 1](https://github.com/JulianLeQuack/drachengame/pull/1)).
- Drei Häuser, zwei begehbar. Hof, Häuser und Figur wurden in [PR 3](https://github.com/JulianLeQuack/drachengame/pull/3) verfeinert.
- Öffentliche Debug-APK für Gerätetests nach jedem erfolgreichen PR-Merge in main mit bestandenem Release-Build ([PR 7](https://github.com/JulianLeQuack/drachengame/pull/7)). Der öffentliche Testschlüssel ist für Produktionssignaturen ungeeignet.

[Spec und Kriterien A1–A22](SPEC.md) gelten weiter. Neue dauerhafte Entscheidungen hier mit Grund und Issue-Link ergänzen.
