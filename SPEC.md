# Ziel und Grenzen
**Wer braucht was?** Julian will ein Android-Spiel in 3rd-Person: Man läuft über einen Hof und in alte Häuser hinein. Optik Low-Poly, Performance auf Android-Handys hat Vorrang.

**Erster Umfang (Prototyp):**
- Spielfigur: dicker Mann, braune zerzauste Haare, 5-Tage-Bart, schwarzes T-Shirt, graue Jogginghose, barfuß (aus einfachen Low-Poly-Formen, ohne Skelett-Animation; Geh-Wippen per Code).
- Steuerung: linker Touch-Joystick (Bewegung), rechte Bildschirmhälfte wischen (Kamera drehen). Desktop-Fallback WASD + Maus für Tests.
- Welt: ein Hof (Boden, Zaun/Mauer), 3 alte Häuser, davon 2 begehbar (je 1 Raum, offene Türöffnung ohne Ladebildschirm, Innen-Kollision), 1 nur Kulisse.
- Kamera: Verfolger-Kamera, weicht Wänden aus (kein Durchblicken durch Wände).

**Bewusst draußen:** Gegner, Kampf, Inventar, Speichern, Sound, Menüs, Skelett-Animation, Mehrspieler, Play-Store-Release, Signierung, fremde/KI-generierte Assets.

# Entscheidungen und Plan
- **Engine (Annahme, nicht in CLAUDE.md festgelegt):** Godot 4.x, GDScript. Nur ein Skript-Typ, keine Fremd-Plugins.
- **Renderer:** Vorschlag *Compatibility* (OpenGL ES 3) statt *Mobile* (Vulkan): läuft auf mehr und älteren Handys, ist in der Cloud ohne GPU prüfbar. Offene Frage 1.
- **Assets:** alles prozedural/aus Primitiven, Vertex-Farben bzw. flache Materialien, keine Texturen, kein Schatten-Mapping außer einem optionalen weichen Blob-Schatten. So keine Lizenz- und Größenrisiken.
- **Performance-Budget:** Zielgerät Mittelklasse-Handy; ≥ 30 FPS Pflicht, 60 FPS Ziel; < 50 000 Dreiecke sichtbar; < 100 Draw Calls; Render-Auflösung fest auf 1280×720 (Stretch-Modus „viewport“, auf dem Handy hochskaliert; `scaling_3d` gibt es im Compatibility-Renderer von 4.4 nicht); APK < 50 MB; keine Echtzeit-Schatten, kein MSAA.
- **Struktur:** `project.godot`, `scenes/main.tscn`, `scripts/` (Welt, Figur+Kamera, Touch-Steuerung, Builder), `tests/` (headless + Render-Messung). Welt und Figur werden im Code erzeugt.
- **Risiken:** (1) Android-Export braucht Export-Templates und Android SDK; Netzwerk der Cloud erlaubt evtl. nicht alle Quellen. (2) Touch lässt sich in der Cloud nur emulieren. (3) Echte FPS-Messung nur auf Gerät, in der Cloud nur Szenen-Statistik (Dreiecke, Draw Calls).
- **Schritte:** S1 Projekt + Hof + Figur laufen (Desktop). S2 Touch-Joystick + Kamera. S3 Häuser mit Innenraum und Kollision. S4 Export-Preset + Debug-APK + Performance-Einstellungen. Alles in einem PR.
- **Stack-Checks (nur wenn nützlich):** `gdformat --check` / `gdlint` (gdtoolkit, PyPI), Godot headless Import + Tests. Dependabot nur für GitHub Actions.

# Abnahme
Soll jeweils beobachtbar; „Test“ = automatisiert (headless, `bash scripts/check.sh`), „Weg“ = kurzer Nutzerweg.

| ID | Ausgangslage / Aktion | Soll | Test | Weg |
| --- | --- | --- | --- | --- |
| A1 | Projekt frisch geklont, `bash scripts/check.sh` | Import, Lint und alle Tests laufen, Exit 0; bei Fehler Exit ≠ 0 | Skript selbst | – |
| A2 | Spiel startet | Hauptszene lädt ohne Fehler/Warnungen im Log; Hof mit 3 Häusern und Figur sichtbar | Szene laden, Knoten zählen | Start, Screenshot |
| A3 | Figur im Spiel | Figur hat Haare, Bart, schwarzes Shirt, graue Hose, nackte Füße (Farb-/Teilprüfung der Knoten), Körper sichtbar breiter als Standardfigur | Knoten + Materialfarben prüfen | Screenshot von vorn/hinten |
| A4 | Joystick nach vorn ziehen | Figur läuft in Kamerarichtung, Geschwindigkeit proportional zum Ausschlag; Loslassen = Stillstand | simulierte Eingabe, Position ändert sich | Joystick bedienen (Emulation) |
| A5 | Kamera-Wischen rechts | Kamera dreht um die Figur; Nick-Winkel begrenzt (z. B. −60°…+20°) | simulierter Drag, Winkelgrenzen | Wischen |
| A6 | Figur läuft gegen Zaun/Hauswand | Figur geht nicht hindurch (Position bleibt außerhalb) | Kollisionstest | Gegen Wand laufen |
| A7 | Figur läuft durch Tür in Haus 1 und Haus 2 | Figur erreicht Innenraum, bleibt auf Boden, Innenwände blockieren; kein Ladebildschirm | Pfadtest durch Tür | Hinein- und herauslaufen |
| A8 | Kamera hinter Wand im Innenraum | Kamera rückt vor die Wand, Figur bleibt sichtbar | Kamera-Rays | Im Haus drehen |
| A9 | Leere Eingabe / Gleichzeitig Joystick + Wischen | kein Absturz, beide Eingaben unabhängig (Multitouch) | simulierte parallele Events | Beides gleichzeitig |
| A10 | Figur läuft an Weltrand | Figur bleibt im Spielfeld (Begrenzung), fällt nicht ins Leere | Grenztest | zum Rand laufen |
| A11 | Szenen-Statistik der Hauptszene | ≤ 50 000 sichtbare Dreiecke, ≤ 100 Draw Calls, keine Texturen > 512 px | statisch headless + Render-Messung (OpenGL, Software-Renderer unter xvfb) | – |
| A12 | Gerätetest Android (manuell durch Julian, in der Cloud BLOCKIERT) | Debug-APK installiert, startet, ≥ 30 FPS in Hof und Haus, Touch funktioniert | – | APK installieren, Hof + 2 Häuser ablaufen |
| A13 | Export-Preset | `godot --headless --export-debug Android` erzeugt APK < 50 MB, sofern SDK/Templates erreichbar | in check.sh optional, sonst BLOCKIERT melden | – |

**Negativfälle:** A6, A8, A9, A10 sowie fehlende Szenen/Skripte (A1/A2 schlagen mit Exit ≠ 0 fehl).

# Reproduktion
- **Laufzeit:** Godot 4.4.1-stable (Linux-Binary, SHA512 in `scripts/check.sh` geprüft, Download von GitHub-Releases), Python 3 + `requirements.txt` (mit Hashes) für gdtoolkit, `xvfb-run` für die Render-Messung (sonst übersprungen).
- **Installation/Tests/Build:** `bash scripts/check.sh` (Godot laden, Lint, Import, Headless-Tests A2–A11, Render-Messung; Android-Export nur mit `EXPORT_ANDROID=1`, `ANDROID_SDK_ROOT` und Export-Templates).
- **Start Desktop:** `build/godot --path .` (WASD, Maus ziehen = Touch-Emulation: linke Hälfte Joystick, rechte Hälfte Kamera). Screenshots: `xvfb-run -a build/godot --path . --rendering-driver opengl3 -s tests/render_check.gd -- ordner`.
- **Start Android:** Godot-Editor 4.4.1 mit Android-Export-Templates und SDK, Preset „Android“ (`export_presets.cfg`, arm64, ohne Secrets) → Debug-APK (A12/A13).
- **Testdaten:** keine Fremddaten, alles im Repo erzeugt.
- **Aufräumen:** `build/` und `.godot/` löschen (beide in `.gitignore`).
