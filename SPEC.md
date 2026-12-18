# Ziel und Grenzen
**Wer braucht was?** Julian will ein Android-Spiel in 3rd-Person: Man läuft über einen Hof und in alte Häuser hinein. Optik Low-Poly, Performance auf Android-Handys hat Vorrang.

**Erster Umfang (Prototyp):**
- Spielfigur: dicker Mann, braune zerzauste Haare, 5-Tage-Bart, schwarzes T-Shirt, graue Jogginghose, barfuß (als Low-Poly-GLB, ohne Skelett-Animation; Geh-Wippen per Code).
  - Für die Spielfigur gilt eine einzige Ausnahme vom Ausschluss realer Vorbilder. Das Modell „Drachenlord“ aus [PR #14](https://github.com/JulianLeQuack/drachengame/pull/14) darf als optimiertes GLB verwendet werden. Ausnahme zu A29 für diese Figur — nur für die per SHA-256 festgelegten Dateien `Character.stl` und `Resident.glb` aus PR #14 ist der Eintrag „Ungeklärt“ mit Remix-Quelle zulässig.
- Steuerung: linker Touch-Joystick (Bewegung), rechte Bildschirmhälfte wischen (Kamera drehen). Desktop-Fallback WASD + Maus für Tests.
- Welt: ein Hof (Boden, Zaun/Mauer), 4 alte Häuser, davon 2 begehbar (je 1 Raum, offene Türöffnung ohne Ladebildschirm, Innen-Kollision), 2 nur Kulisse.
- Kamera: Verfolger-Kamera, weicht Wänden aus (kein Durchblicken durch Wände).

**Erweiterung 1 – Hofdetails (aus Merge PR 3 abgeleitet, nachträglich spezifiziert):**
- Gesicht: Augen, Brauen, Nase an der Figur.
- Hof: Wege zu den offenen Türen und ein Querweg; Häuser mit Zierleisten, Fensterläden, Fenstern; Innenraum mit Bettdecke/Kissen und Regalbrettern; zweite Brunnenstütze.
- Wege sind rein optisch (keine Kollision, höchstens 0,04 m hoch, Figur bleibt nicht hängen).
- Zierleisten und Fenster je Haus in einer Mesh-Oberfläche, damit das Draw-Call-Budget hält.

**Erweiterung 2 – APK als GitHub-Release (Wunsch Julian):** Eine installierbare Debug-APK soll als Release-Datei bereitstehen, damit Julian lokal auf dem Handy testen kann. Auslöser ist jeder PR-Merge in `main`. GitHub erstellt den Tag automatisch. Debug-signiert, kein Play-Store-Release.

**Erweiterung 3 ([#9](https://github.com/JulianLeQuack/drachengame/issues/9)):** Fiktiver Hof (40 × 40 m) mit vier Häusern. Die GLB-Modelle nutzen Vertexfarben. Quellen und Lizenzen stehen in `assets/LICENSES.md`. A33 erfordert ein echtes Android-Gerät.

**Erweiterung 4 ([#10](https://github.com/JulianLeQuack/drachengame/issues/10)):** Die Axt dient nur zum Üben an zwei Strohpuppen. Schlag per Linksklick, Wurf mit F oder über die beiden Touch-Tasten. Der Wurf folgt der Kamera. Aufheben erfolgt automatisch in 1,5 m Nähe, ohne Rückruftaste.

**Bewusst draußen:** Gegner und Lebenspunkte, Inventar, Speichern, Sound, Menüs, Skelett-Animation, Mehrspieler, Play-Store-Release, Release-Signierung (nur Debug-Signatur), reale Vorbilder, KI-generierte Assets und Modelle ohne CC0- oder CC-BY-Lizenz.

# Entscheidungen und Plan
- **Engine (Annahme, nicht in CLAUDE.md festgelegt):** Godot 4.x, GDScript. Nur ein Skript-Typ, keine Fremd-Plugins.
- **Renderer** Godot 4.4.1 Mobile (Vulkan), Zielplattform Android ab 8 mit Vulkan 1.1 und arm64. Kein OpenGL-Fallback im Spiel. Der GLB-Import im Editor kann weiterhin OpenGL verwenden.
- **Assets** GLB-Dateien bis 10 MB mit Vertexfarben. Gebackenes Licht auf Wänden und Böden, textile Normalmap und Haarkarten mit Alpha-Scissor. Keine Echtzeit-GI.
- **Budget gemäß [#11](https://github.com/JulianLeQuack/drachengame/issues/11)** ≤ 95 Draw Calls, ≤ 100 000 Dreiecke (Figur ≤ 15 000), Figur-Atlas ≤ 1024 px, Welt-Atlas ≤ 2048 px, Lightmaps zusammen ≤ 4096². ETC2/ASTC für importierte Texturen. APK < 100 MB. Eine orthogonale Schattenkaskade für die Figur bis 9 m. 1280 × 720, kein MSAA. Ziel 60 FPS auf S25, 30 FPS auf Mittelklasse in Niedrig.
- **Struktur:** `project.godot`, `scenes/main.tscn`, `scripts/` (Welt, Figur+Kamera, Touch-Steuerung, Builder), `tests/` (headless + Render-Messung). Godot importiert die GLB-Dateien aus `assets/`.
- **Budget-Regel Erweiterung 1:** jede weitere Optik-Erweiterung muss ≤ 95 halten, sonst vorher Spec ändern (Julian entscheidet).
- **Release-Weg (von Julian gewählt):** eigener Workflow `release.yml`, bei Push auf `main` mit bestätigtem PR-Merge, mit `permissions: contents: write` nur in diesem Workflow (Template-Regel „Schreibrechte aus“ wird dafür bewusst gelockert). Er führt `scripts/check.sh` mit `EXPORT_ANDROID=1` aus, verwendet den festen öffentlichen Debug-Keystore (kein Secret) und hängt `drachengame-<tag>-debug.apk` plus `.sha256` an ein neues Release.
- **Risiko Release:** Julian hat den festen öffentlichen Testschlüssel gewählt. Jeder kann damit Updates signieren. Nur APKs direkt aus diesem Repository installieren. Niemals für produktive Apps verwenden. Bei einem älteren abweichenden Schlüssel ist einmaliges Deinstallieren nötig. Der Android-SDK-Pfad und die Export-Templates (Download von GitHub) müssen im 10-Minuten-Limit des Runners laufen.
- **Risiken:** (1) Android-Export braucht Export-Templates und Android SDK; Netzwerk der Cloud erlaubt evtl. nicht alle Quellen. (2) Touch lässt sich in der Cloud nur emulieren. (3) Echte FPS-Messung nur auf Gerät, in der Cloud nur Szenen-Statistik (Dreiecke, Draw Calls).
- **Schritte:** S1 Projekt + Hof + Figur laufen (Desktop). S2 Touch-Joystick + Kamera. S3 Häuser mit Innenraum und Kollision. S4 Export-Preset + Debug-APK + Performance-Einstellungen. Alles in einem PR.
- **Stack-Checks (nur wenn nützlich):** `gdformat --check` / `gdlint` (gdtoolkit, PyPI), Godot headless Import + Tests. Dependabot für GitHub Actions und pip.

# Abnahme
Soll jeweils beobachtbar; „Test“ = automatisiert (headless, `bash scripts/check.sh`), „Weg“ = kurzer Nutzerweg.

| ID | Ausgangslage / Aktion | Soll | Test | Weg |
| --- | --- | --- | --- | --- |
| A1 | Projekt frisch geklont, `bash scripts/check.sh` | Import, Lint und alle Tests laufen, Exit 0; bei Fehler Exit ≠ 0 | Skript selbst | – |
| A2 | Spiel startet | Hauptszene lädt ohne Fehler/Warnungen im Log; Hof mit 4 Häusern und Figur sichtbar | Szene laden, Knoten zählen | Start, Screenshot |
| A3 | Figur im Spiel | Figur hat Haare, Bart, schwarzes Shirt, graue Hose, nackte Füße (Farb-/Teilprüfung der Knoten), Körper sichtbar breiter als Standardfigur | Knoten + Materialfarben prüfen | Screenshot von vorn/hinten |
| A4 | Joystick nach vorn ziehen | Figur läuft in Kamerarichtung, Geschwindigkeit proportional zum Ausschlag; Loslassen = Stillstand | simulierte Eingabe, Position ändert sich | Joystick bedienen (Emulation) |
| A5 | Kamera-Wischen rechts | Kamera dreht um die Figur; Nick-Winkel begrenzt (z. B. −60°…+20°) | simulierter Drag, Winkelgrenzen | Wischen |
| A6 | Figur läuft gegen Zaun/Hauswand | Figur geht nicht hindurch (Position bleibt außerhalb) | Kollisionstest | Gegen Wand laufen |
| A7 | Figur läuft durch Tür in Haus 1 und Haus 2 | Figur erreicht Innenraum, bleibt auf Boden, Innenwände blockieren; kein Ladebildschirm | Pfadtest durch Tür | Hinein- und herauslaufen |
| A8 | Kamera hinter Wand im Innenraum | Kamera rückt vor die Wand, Figur bleibt sichtbar | Kamera-Rays | Im Haus drehen |
| A9 | Leere Eingabe / Gleichzeitig Joystick + Wischen | kein Absturz, beide Eingaben unabhängig (Multitouch) | simulierte parallele Events | Beides gleichzeitig |
| A10 | Figur läuft an Weltrand | Figur bleibt im Spielfeld (Begrenzung), fällt nicht ins Leere | Grenztest | zum Rand laufen |
| A11 | Szenen-Statistik der Hauptszene | ≤ 100 000 sichtbare Dreiecke, ≤ 95 Draw Calls, Texturgrenzen gemäß A47 | statisch headless + Render-Messung (Mobile/Vulkan, Software-Renderer unter xvfb) | – |
| A12 | Gerätetest Android (manuell durch Julian, in der Cloud BLOCKIERT) | Debug-APK installiert, startet, ≥ 30 FPS in Hof und Haus, Touch funktioniert | – | APK installieren, Hof + 2 Häuser ablaufen |
| A13 | Export-Preset | `godot --headless --export-debug Android` erzeugt APK < 100 MB, sofern SDK/Templates erreichbar | in check.sh optional, sonst BLOCKIERT melden | – |
| A14 | Figur von vorn | Augen (2), Brauen (2) und Nase vorhanden, in Haut-/Haar-/Dunkelfarbe; Gesicht blickt in Laufrichtung | Knoten `Eye*`, `Brow*`, `Nose` + Farben prüfen | Screenshot von vorn |
| A15 | Figur läuft vom Start über Weg zu Haus A und Haus B | Wege `HouseAPath`, `HouseBPath`, `CrossPath` existieren, ohne Kollision, Höhe ≤ 0,04 m; Figur läuft ohne Hängenbleiben darüber und durch die Tür | Knoten- und Höhenprüfung, Pfadtest wie A7 über den Weg | Weg entlanglaufen |
| A16 | Zierleisten und Fenster der Häuser | je Haus genau ein `Trim`-Mesh mit 1 Oberfläche; Fenster und Leisten blockieren Tür und Innenraum nicht (A7 bleibt grün); C und D bleiben geschlossen | Knoten zählen, A7 erneut | Screenshot Haus außen und innen |
| A17 | Budget nach Erweiterung 1 | ≤ 95 statische Draw Calls, ≤ 100 000 Dreiecke; gemessen in allen sechs Ansichten ≤ 95 Draw Calls | A11 mit verschärfter Grenze | – |
| A18 | Importfehler in Godot (Negativfall: z. B. kaputte Szene/Skript) | `scripts/check.sh` endet mit Exit ≠ 0 und nennt den Fehler; ohne Fehler Exit 0 | Test mit absichtlich defekter Datei im Review | – |
| A19 | PR auf main gemergt (Beispiel Lauf 2) | Workflow `release.yml` läuft, `check.sh` grün, Release `v0.1.1` enthält `drachengame-v0.1.1-debug.apk` und `.sha256` (Prüfsumme stimmt) | Workflow-Lauf in frischem Fork/Testrepo oder `act`-freie Trockenprüfung des Skripts, `sha256sum -c` | Release-Seite öffnen, APK laden |
| A20 | Inhalt der Release-APK | < 100 MB, nur arm64-v8a, `apksigner verify` erfolgreich, Paketname `com.drachengame.prototype`, versionName = Tag ohne `v` | `aapt`/`apksigner` im Skript | – |
| A21 | Negativfälle Release | Direkter Push, separater Tag, rotes `check.sh` oder bereits vorhandenes Release: kein Release bzw. Fehler, vorhandene Datei wird nicht überschrieben; kein Release bei offenen oder ungemergt geschlossenen PRs; keine Secrets; Actions auf volle SHAs gepinnt | Workflow-Datei prüfen (Trigger, permissions, Pins), Fehlerlauf mit kaputtem Check | – |
| A22 | Julian lädt APK vom Release aufs Handy | Installation (unbekannte Quelle erlaubt), App startet, Hof + 2 Häuser begehbar; Teil von A12 | – | APK laden, installieren, spielen |
| A23 | Figur wird aus `assets/character/*.glb` geladen und ersetzt die Code-Figur; Knoten für Haare, Bart, Shirt, Hose, Füße benannt (`Hair`, `Beard`, `Shirt`, `Pants`, `FootL`, `FootR`); Bart, Haare und Kleidung in den geforderten Farben | A3 und A14 angepasst: Knoten, Materialfarben, AABB-Breite ≥ 0,9 m | Screenshot vorn/hinten |
| A24 | Figurbudget: ≤ 15 000 Dreiecke, ≤ 3 Materialien oder Mesh-Oberflächen, Texturen nur ≤ 1024 px (insgesamt ≤ 2 Texturen) | statische Zählung im Test | – |
| A25 | Figur steht auf dem Boden, Kollisionskapsel und Drehung zur Laufrichtung wie A4/A6; Füße berühren den Boden (barfuß, keine Schuhe sichtbar) | A4, A6 unverändert grün, Fußhöhe ≤ 0,05 m über Boden | Laufen, Screenshot |
| A26 | Welt aus `assets/world/*.glb` oder weiterhin prozedural plus Modelle für Häuser; ≥ 4 Häuser, davon ≥ 2 begehbar, Hofgröße ≥ 40×40 m, Zaun/Rand begrenzt | A2, A6, A7, A10 für alle Häuser grün | Hof ablaufen, Häuser betreten |
| A27 | Welt-Budget gesamt (Figur + Welt): ≤ 100 000 sichtbare Dreiecke, ≤ 95 Draw Calls, Texturen gemäß A47, insgesamt ≤ 8 Texturen oder ein Atlas; Materialien je Haus zusammengelegt | A11/A17 mit Render-Messung in allen Ansichten | – |
| A28 | Kollision der Welt aus vereinfachten Boxen/Konvex-Formen, nicht aus dem Render-Mesh | Knotenprüfung, A6 bis A8 grün | – |
| A29 | Lizenzen: `assets/LICENSES.md` nennt je Datei Quelle, Autor, Lizenz, Link; nur CC0 oder CC-BY; keine NC/ND; Test schlägt fehl, wenn eine Asset-Datei ohne Eintrag liegt | Skriptprüfung in `check.sh` | – |
| A30 | APK-Größe < 100 MB mit allen Assets | Export in `check.sh` oder Release-Workflow (A13, A20) | – |
| A31 | Kamera und Innenräume (A8) funktionieren auch mit den neuen Modellen: Kamera bleibt vor der Wand, Sicht frei | A8 für alle begehbaren Häuser | im Haus drehen |
| A32 | Negativfälle: fehlende oder defekte `.glb` führt zu Exit ≠ 0 in `check.sh` mit Fehlermeldung; Datei mit Textur über dem jeweiligen Budget oder Dreiecksbudget überschritten schlägt den Test fehl | absichtlich defekte Datei im Review | – |
| A33 | Handy-Test (manuell durch Julian): ≥ 30 FPS, Figur und Welt sehen wie erwartet aus | – | APK aus Release installieren (A22) |
| A34 | Axt hängt in der rechten Hand (`HandR/Axe`), ≤ 500 Dreiecke, 1 Material; Haltung ändert Figurbreite/Kollision nicht (A4, A6 bleiben grün) | Knoten, Dreiecke, A4/A6 | Screenshot |
| A35 | Schlag-Taste: Schwung dauert 0,4 s, Trefferzone nur in den mittleren 0,2 s aktiv, Abklingzeit 0,6 s; Spam startet keinen zweiten Schlag davor | simulierte Taste, Zustand und Zeit prüfen | Taste drücken |
| A36 | Schlag trifft Ziel in ≤ 1,6 m vor der Figur einmal pro Schwung; Treffer markiert das Ziel (Wackeln, Zähler); kein Treffer durch Wand | Ziel vor/hinter Wand, Zähler | Ziel anschlagen |
| A37 | Wurf-Taste: Axt verlässt die Hand, fliegt Bogen in Kamerarichtung (Start 18 m/s), dreht sich, Wurfweite ≤ 30 m; Hand ist leer, Schlag gesperrt | Bahn und Zustand prüfen | werfen |
| A38 | Axt trifft Wand, Boden, Zaun oder Ziel: bleibt stecken bzw. liegt dort, kein Durchfliegen, auch nicht bei Tür/Rahmen; Treffer an Ziel zählt wie A36 | Raycast je Frame (Tunneling-Test mit 60 und 30 FPS) | gegen Haus, Zaun werfen |
| A39 | Aufheben: Figur in ≤ 1,5 m Nähe nimmt Axt automatisch auf; vorher kein Aufnehmen aus größerer Distanz | Abstandstest | hinlaufen |
| A40 | Negativfälle: Wurf ohne Axt in der Hand tut nichts; Axt außerhalb der Welt (y < −10 oder Außengrenze) wird in die Hand zurückgesetzt; Wurf/Schlag gleichzeitig mit Joystick und Kamera-Wischen (Multitouch) stört beides nicht; kein Absturz | Tests für jeden Fall | Multitouch |
| A41 | Performance: Draw Calls + Axt ≤ Budget aus A27/A17; Physikaufwand pro Frame ≤ 1 Raycast + 1 Area für die Axt | statische Zählung, Render-Messung | – |
| A42 | Touch-Tasten ≥ 96 px (bei 1280×720) groß, nicht auf der Kamera-Wisch-Fläche versteckt; Wisch daneben dreht weiter die Kamera | Treffertest der Taste | Handy (A33) |

**Negativfälle:** A6, A8, A9, A10, A16 (Haus C), A18, A21, A32 sowie fehlende Szenen/Skripte (A1/A2 schlagen mit Exit ≠ 0 fehl).

# Reproduktion
- **Laufzeit:** Godot 4.4.1-stable (Linux-Binary, SHA512 in `scripts/check.sh` geprüft, Download von GitHub-Releases), Python 3 + `requirements.txt` (mit Hashes) für gdtoolkit, `xvfb-run` oder ein Display mit OpenGL und Mesa-Vulkan-Treiber für den Editor beim GLB-Import und Render-Messung.
- **Installation/Tests/Build:** `bash scripts/check.sh` (Godot laden, Lint, Import, Headless-Tests A2–A11 und Modelltests, Render-Messung; Android-Export nur mit `EXPORT_ANDROID=1`, `ANDROID_SDK_ROOT` und Export-Templates).
- **Start Desktop:** `build/godot --path .` (WASD, Maus ziehen = Touch-Emulation: linke Hälfte Joystick, rechte Hälfte Kamera). Screenshots: `xvfb-run -a build/godot --path . --rendering-driver vulkan -s tests/render_check.gd -- ordner`.
- **Start Android** Mit Android-SDK (Build Tools ab 35), Java und Godot 4.4.1 Android-Debug-Template `EXPORT_ANDROID=1 bash scripts/check.sh` ausführen. Erst das Skript setzt im unsignierten Export die Anforderungen Android 8 und Vulkan 1.1, richtet die APK aus und signiert `build/drachengame-debug.apk` mit dem öffentlichen Testschlüssel (A12/A13).
- **Testdaten:** keine Fremddaten, Modelle im Repo dokumentiert.
- **Aufräumen:** `build/` und `.godot/` löschen (beide in `.gitignore`).

## Debug-Release
Der Workflow prüft den Merge-SHA über die GitHub-API. Nach erfolgreichen Tests erstellt er am geprüften Commit den Tag `v0.1.N` (N = Workflow-Laufnummer minus eins) und das Release. Android versionCode entspricht der Laufnummer. Übersprungene oder fehlgeschlagene Läufe können Lücken verursachen. Wiederholungen überschreiben keine Tags oder Releases. Für einen lokalen Probelauf mit installiertem Android-SDK, Java und Godot 4.4.1 Android-Debug-Template unter Linux dient `ANDROID_SDK_ROOT=/pfad/zum/sdk bash scripts/release.sh v0.1.0`. Die APK und ihre SHA-256-Datei liegen danach unter `build/`. Das Skript veröffentlicht nichts. Der öffentliche PKCS12-Testschlüssel liegt als Base64 in `scripts/public-debug.p12.b64` (Alias androiddebugkey, Passwort android). Der Export prüft den festgelegten Zertifikatsfingerabdruck.


## Erweiterung 5 – Mobile-Grafik

| ID | Soll | Test | Weg |
| --- | --- | --- | --- |
| A43 | Welt nutzt gebackene Lightmaps (`LightmapGI` mit `.lmbake`/`.exr`), keine Echtzeit-GI-Knoten (VoxelGI/SDFGI) im Projekt | Szene scannen, Datei vorhanden | Screenshot mit weichem Licht in Häusern |
| A44 | Häuser innen sichtbar anders beleuchtet als außen, Schatten unter Dachüberstand, Innenräume nicht pechschwarz | Helligkeitsprüfung im Render-Screenshot (Mittelwert innen ≥ definierter Wert) | Haus betreten |
| A45 | Kleidung: Shirt und Hose mit Normalmap/Faltenoptik, leichtes Saumschwingen im Shader beim Laufen (Amplitude vom Tempo abhängig, bei Stillstand 0) | Shader-Parameter, Test mit Stillstand/Lauf | Laufen |
| A46 | Haare als Haarkarten mit Alpha-Scissor (kein Alpha-Blending), ≤ 2 Materialien, kein Flackern; Bart und Haar bleiben braun | Materialprüfung | Screenshot |
| A47 | Budgets aus „Vorgeschlagene Budgets“ eingehalten, gemessen in vier Ansichten | Render-Messung unter xvfb | – |
| A48 | Figur ohne Echtzeit-GI korrekt eingefärbt: Umgebungslicht in Häusern angepasst, Figur nicht unnatürlich hell/dunkel | Helligkeitsprüfung | Screenshot außen/innen |
| A49 | FPS-Anzeige (Debug, ein/aus) im Spiel, loggt Mittel, 1 % Low und Maximalwert über 60 s | Skripttest der Messung | Handy |
| A50 | **S25-Test (Julian):** ≥ 60 FPS im Hof und in beiden begehbaren Häusern bei Standard-Einstellungen, 1 % Low ≥ 45 FPS, Gerät ohne starke Erwärmung in 5 Minuten | – | A49-Werte als Bericht an Julian |
| A51 | Fallback: Qualitätsschalter „Niedrig“ (keine Echtzeit-Schatten, einfachere Haare) hält ≥ 30 FPS auf Mittelklasse | Schalter getestet, Knoten geprüft | Schalter umlegen |
| A52 | Negativfälle: fehlende Lightmap-Datei lässt das Spiel laufen (Warnung, Licht ohne GI) statt abzustürzen; Shader-Kompilierfehler lassen `check.sh` scheitern | Fehlerlauf mit defekter Datei | – |
| A53 | `check.sh` misst Draw Calls und Dreiecke mit dem Mobile-Renderer, sofern Software-Vulkan verfügbar ist; sonst nur statische Zählung und Meldung BLOCKIERT für die Render-Messung. Kein stilles Überspringen. | Lauf in frischer Cloud, Meldung prüfen | – |

**Bedienung und Messung** Oben links zwischen Hoch und Niedrig wechseln. FPS startet oder stoppt die Messung. Alle 60 s erscheinen Mittelwert, Kehrwert der mittleren Dauer des langsamsten Prozents der Frames und Maximum im Log und in der Anzeige. Je eine Minute im Hof und in beiden Häusern messen. Nach fünf Minuten Erwärmung prüfen. Die Renderprüfung nutzt sechs Ansichten. Die mittlere Bildhelligkeit im Innenraum muss ≥ 0,08 sein und um mehr als 0,025 vom Hof abweichen. Die Stichprobe auf der Figur muss zwischen 0,012 und 0,92 liegen (Skala 0–1).

**Licht neu backen** Im importierten Projekt mit Godot 4.4.1 zuerst `build/godot --headless -s tools/bake.gd`, nach dem Editor-Reimport `build/godot --headless -s tools/bake.gd -- link`. Das CPU-Verfahren verwendet die statischen Kollisionen und zusätzliche Dachflächen zur Berechnung von Sonnenlicht und Himmelsabschattung. `tools/normal.gd` erzeugt die Faltentextur. Alle erzeugten Dateien unter lighting/ sind projektintern.
