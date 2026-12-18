# Drachengame

Ein Android-Prototyp in Godot 4.4.1. Erkunde den Hof und betrete zwei der drei Häuser. Links steuerst du die Figur, rechts drehst du die Kamera.

## Spielen und testen

- **Android** · [Releases dieses Repos](https://github.com/JulianLeQuack/drachengame/releases) öffnen, Debug-APK und SHA-256-Datei derselben Version laden und Prüfsumme vergleichen. Nur aus diesem Repo installieren. Der öffentliche Debug-Schlüssel kann von jedem verwendet werden und belegt keine Herkunft.
- **Linux** · Mit Python 3 und möglichst `xvfb-run` im Repo `bash scripts/check.sh` ausführen. Anschließend `build/godot --path .` starten. Mit WASD und gezogener Maus testen. Ohne Xvfb entfällt die Render-Messung.
- **Android-Build** · SDK, Java und Godot-Export-Templates einrichten. Befehle und Abnahmekriterien stehen in [SPEC.md](SPEC.md#reproduktion). Ein grüner PR-Check allein belegt weder APK-Export noch Touch-Bedienung oder Bildrate.

## 1 · Einmal einrichten

Ein Claude-Projekt mit diesem Repo und ein Codex-Cloud-Chat pro Aufgabe genügen. Beschränke beide Zugriffe auf dieses Repo. Kein eigener Server, ChatGPT-Projekt, Webhook oder kostenpflichtiger KI-Aufruf aus Actions nötig.

Unter **Settings → General → Features** Issues aktivieren. Nach dem Merge erscheinen unter [New issue](https://github.com/JulianLeQuack/drachengame/issues/new/choose) die Formulare für Features und Fehler. Bei automatisch erstellten PRs ggf. die [PR-Vorlage](.github/pull_request_template.md) von Hand übernehmen.

## 2 · GitHub Free und Sicherheit

- **Settings → Rules → Rulesets** · Für main die bestehende Regel aktiv lassen. PR verlangen, 0 formale Approvals, Diskussionen auflösen, Branch aktuell halten, `verify` verpflichtend. Löschen und Force-Push sperren. Deine Issue-Freigabe und Claudes Urteil bleiben manuelle Prüfpunkte.
- **Settings → Actions → General** · Leserechte als Standard, keine PR-Freigaben durch Actions. Änderungen an Workflows und Build-Skripten besonders prüfen. Nur der Release-Job benötigt `contents: write` für Tag und Veröffentlichung.
- **Settings → Code security** · Dependency Graph, Dependabot Alerts und Security Updates prüfen. Keine kostenpflichtigen Extras aktivieren.
- Das öffentliche Repo nutzt Standard-Linux-Runner. [Checks](.github/workflows/checks.yml) prüft Projektdateien und startet die Godot-Tests. Der [Release-Workflow](.github/workflows/release.yml) prüft nach einem PR-Merge auf main den Merge-Commit, baut und veröffentlicht bei Erfolg die Debug-APK. **Das gilt auch für Dokumentations-PRs.** Bei Wechsel auf privat zuerst Kontingent, Ausgabenstopp und verfügbaren Branchschutz prüfen.

## 3 · Claude fragt nach und plant ein Issue

Erstelle ein Claude-Projekt für das Repo. Beschränke den GitHub-Zugriff auf dieses Projekt. Nutze als Projektanweisung:

> Folge CLAUDE.md. Plane und prüfe auf Deutsch. Stelle zuerst Rückfragen und warte auf meine Antworten. Überlasse die Implementierung Codex.

**Erster Auftrag**

> Ich möchte … für … . Kläre meine Wünsche und entwirf ein Feature-Issue mit Abnahmekriterien. Noch nichts programmieren.

Claude fragt bei Projektstart und wesentlichen Erweiterungen in Runden mit höchstens drei Fragen nach. Entscheide über Ziel, wichtigsten Nutzerweg, Grenzen und offene Produktfragen. Lass dir bestätigte Wünsche und Vorschläge getrennt zeigen.

1. Übernimm den Entwurf unter **Issues → New issue → Feature**. Für Fehler wähle **Fehler** und ergänze Schritte, Umgebung, Ist, Soll und Regressionstest. Ein Issue pro unabhängig abnehmbarer Änderung.
2. Prüfe jede ID. Beispiel für einen Kameratest — An eine Hauswand gehen und die Kamera drehen. Die Wand darf nicht durchsichtig werden. Automatischen Kollisionstest und Sichtprüfung einplanen.
3. Sobald die Anforderungen stimmen, kommentiere selbst **FREIGEGEBEN für die Umsetzung gemäß aktuellem Issue-Text**. Bei fachlichen Änderungen erneut bestätigen. Die Freigabe gilt für den beschriebenen Umfang.

### Was bleibt über Chats hinweg erhalten?

| Ort | Inhalt |
| --- | --- |
| [PROJECT.md](PROJECT.md) | Ziel, Grenzen und bestätigte Grundentscheidungen mit Begründung |
| [SPEC.md](SPEC.md) | Gültiges Verhalten, stabile Kriterien-IDs und Testbefehle |
| [CLAUDE.md](CLAUDE.md) und [AGENTS.md](AGENTS.md) | Rollen für Planung, Review und Umsetzung |
| Issue | Geplante Änderung, Testplan und deine Freigabe |
| PR | Umsetzung, Tests, Befunde und Abnahme |

Aktualisiere den Projektkontext vor jeder Übergabe. Ohne GitHub-Zugriff kopierst du die relevanten Dateien, den Issue-Text samt Freigabe oder den Review-Bericht in den jeweiligen Chat. Halte wichtige Entscheidungen im Repo fest. Neue Chats kennen frühere Gespräche nicht zuverlässig.

## 4 · Codex baut und testet

Wähle in Codex Cloud das Repo und den Standardbranch als Ausgangspunkt. Nutze eine isolierte Umgebung mit Testdaten und nur nötigen Paketquellen. Codex liest AGENTS.md im ausgecheckten Repo. Starte für jedes Feature oder jeden Bug einen eigenen Chat.

> Implementiere Issue #8 gemäß AGENTS.md. Baue und teste in der Cloud. Erstelle einen PR mit Closes #8.

Ersetze die Beispielnummern durch deine eigenen. Codex aktualisiert PROJECT.md und SPEC.md im selben PR wie den Code. Die bestehenden Godot-Tests bleiben aktiv. Prüfe Workflow-Änderungen vor der Ausführung. Fehlen Schreibrechte, übernimm den geprüften Diff auf demselben Feature-Branch.

**Ein Issue, ein PR.** Ein Draft zeigt laufende Arbeit und lässt bereits Checks laufen. Nutze ihn, wenn verfügbar. Sonst genügt ein normaler PR, den du erst nach der Abnahme mergst. Prüfe in der Beschreibung die eigene Zeile `Closes #8` und das Ziel `main` bzw. den Standardbranch. GitHub schließt das verknüpfte Issue beim Merge. Bei reiner Wartung wie Dependabot ist kein künstliches Issue nötig.

Nach dem eigenen Test **Ready for review** wählen.

## 5 · Claude prüft unabhängig

Gib Claude den PR-Link, Branch und aktuellen Head-SHA aus dem PR. Ein Snapshot von main enthält die Änderungen noch nicht. Verwende für die Ausführung eine frische Claude-Code-Cloud-Sitzung, sofern im Konto verfügbar.

> Prüfe PR #9 auf [Branch] bei [SHA] gegen Issue #8 nach CLAUDE.md. Baue frisch, starte selbst und teste die Nutzerwege. Liefere den Review-Kommentar.

Halte das Ergebnis **als Kommentar im PR** fest. Kopiere es bei fehlendem Schreibzugriff selbst hinein. Beispiel:

```text
FEHLER · SHA <vollständiger PR-Head>
Build und Tests · bash scripts/check.sh erfolgreich
Kameratest · An der Hauswand drehen → erwartet freie Sicht auf die Figur, tatsächlich Blick durch die Wand
Schwere · hoch · Beleg <Testausgabe oder Screenshot ohne private Daten>
```

**AKZEPTIERT** gilt nur für den geprüften Commit bei vollständigem Erfolg. **FEHLER** erfordert einen Fix. **BLOCKIERT** bedeutet, dass eine Pflichtprüfung fehlt, etwa wegen Abo-Limit, fehlender VM oder echtem Gerät. Warte auf verfügbares Kontingent oder dokumentiere vereinbarte manuelle Gerätetests selbst. Offene Pflichtprüfungen verhindern die Abnahme. Aktiviere keine kostenpflichtigen Extras.

## 6 · Codex behebt Befunde

Im bisherigen Codex-Chat:

> Behebe die offenen Befunde in PR #9, ergänze Regressionstests und teste erneut. Aktualisiere denselben PR und nenne den neuen SHA.

Bei geändertem Umfang zuerst das Issue klären. Nach jedem neuen Commit, auch nach einem Branch-Update, Schritt 5 wiederholen.

## 7 · Du mergst

- [ ] Issue und Freigabe stimmen mit der Umsetzung überein. Die PR-Beschreibung verknüpft das richtige Issue.
- [ ] Der aktuelle PR-Head entspricht Claudes **AKZEPTIERT**-SHA im PR-Kommentar.
- [ ] **verify** und weitere Pflichtchecks sind grün. Tests und ggf. Build sind wirklich enthalten.
- [ ] Keine offenen Fehler, ungeklärten Diskussionen, unerwarteten Rechte oder Secrets.

Wähle **Squash and merge**, prüfe das geschlossene Issue und lösche den Feature-Branch. Für die nächste Änderung beginne bei Schritt 3.

**Nach dem Merge** · Prüfe unter Actions den Release-Lauf. Teste die veröffentlichte APK auf dem Handy gemäß A12/A22. Halte Version, Gerät, Touch, Bildrate im Hof und in beiden Häusern und Ergebnis im PR fest. Für Fehler ein neues Bug-Issue anlegen. Trenne diese nachgelagerten Release-Tests im Issue von den vor dem Merge fälligen Kriterien. Ein erforderlicher Gerätetest vor dem Merge braucht eine separat gebaute APK des PR-Stands.

**Grenzen der Automatisierung** · Formulare, PR-Beschreibung, Kommentare und Issue-Verknüpfung funktionieren mit GitHub Free. Der bestehende Linux-Job prüft zusätzlich die Vorlagendateien auf Vorhandensein und Inhalt ungleich null Bytes. Deine Freigabe, Claudes Abnahme und die Qualität der Tests kontrollierst du selbst. Dafür gibt es keinen zusätzlichen Workflow, Bot oder Webhook.
