# Von der Idee zum geprüften Pull Request

Ein Repo, ein Claude-Projekt, ein ChatGPT-Projekt. Du wechselst von Hand zwischen beiden. GitHub hält Spec, Code und Checks zusammen. Keine eigenen Webhooks, KI-Aufrufe aus Actions, API-Schlüssel oder automatischen Merges.

**Einmal am Original** unter [Settings → General](https://github.com/JulianLeQuack/sdd-template-v4/settings) **Template repository** aktivieren. Vor der ersten Ableitung prüfen, dass alle Dateien auf main liegen.

## 1 · Repo erstellen

Im Original **Use this template → Create a new repository** wählen, nur den Standardbranch übernehmen und Sichtbarkeit bewusst wählen. Für eigene Ideen empfiehlt sich privat. Prüfe im neuen Repo, dass [.github/workflows/checks.yml](.github/workflows/checks.yml), Dependabot und scripts/check.sh vorhanden sind. Spätere Änderungen am Template kommen nicht automatisch an.

## 2 · GitHub Free je Repo einrichten

| Wo | Was du prüfst |
| --- | --- |
| Konto des Repo-Inhabers → Billing and licensing → Budgets and alerts | Bei privaten Repos teilen sich alle Projekte das enthaltene Kontingent. Für Actions ein Budget von 0 USD mit **Stop usage** setzen, sofern verfügbar. Ohne verlässliche Kostensperre keine kostenpflichtige Nutzung zulassen. Ein Alarm allein stoppt keine Ausgaben. |
| Settings → Actions → General | Actions aktivieren, GitHub-eigene Actions zulassen. Workflow permissions auf Lesen, PR-Erstellung und -Freigabe durch Actions aus. Externe Fork-Läufe vorab prüfen und genehmigen lassen. Keine Secrets hinterlegen. |
| Settings → Security → Code security (Bezeichnung kann variieren) | Dependency graph, Dependabot alerts und Security updates aktivieren, soweit verfügbar. Die [Konfiguration](.github/dependabot.yml) prüft zusätzlich monatlich Action-Versionen. App-Paketmanager erst nach Stackwahl ergänzen. |
| Ebenfalls Code security | Bei öffentlichen Repos kostenlose Secret Scanning / Push Protection und bei unterstützter Sprache optional CodeQL prüfen. Bei privaten Free-Repos keine kostenpflichtigen Advanced-Security-Produkte oder Trials aktivieren. Nur Testdaten verwenden. |
| Settings → Rules → Rulesets | Bei öffentlichen Free-Repos nach dem ersten Lauf für main PR und den Check **verify** verlangen, Force-Push und Löschen sperren. Solo keine zweite GitHub-Stimme verlangen. Bei privaten Free-Repos die Merge-Regeln selbst prüfen, da Branchschutz dort üblicherweise fehlt. |

**Was läuft?** Jeder PR, auch von Dependabot, startet einen Standard-Linux-Job mit zehn Minuten Zeitlimit. Neue Läufe ersetzen veraltete desselben PRs. Kein zusätzlicher Push-Lauf, keine hochgeladenen Artefakte. Öffentliche Repos nutzen kostenlose Standard-Runner. Bei privaten Repos vorab [Kontingent und Abrechnung](https://docs.github.com/en/billing/concepts/product-billing/github-actions) prüfen. Das YAML allein garantiert keine Kostengrenze.

**Erster Funktionstest** unter Actions → Checks → Run workflow auf main. Im Original prüfen PRs und manuelle Läufe nur Dateien und Shell-Syntax. Im abgeleiteten Repo ist Rot bis zur Einrichtung beabsichtigt. Erst die freigegebene Spec und echte Projektbefehle ersetzen die beiden Sperren. GitHub kann deine fachliche Freigabe nicht überprüfen.

## 3 · Claude plant

Erstelle in Claude ein Projekt mit dem Repo-Namen. Füge das Repo als Projektwissen hinzu, sofern verfügbar. Beschränke GitHub-Zugriff auf dieses Repo. Alternativ lade nur [CLAUDE.md](CLAUDE.md), [SPEC.md](SPEC.md) und relevante Dateien hoch. Verwende den folgenden Satz als Projektanweisung.

> Folge CLAUDE.md. Frage bei Lücken nach. Antworte knapp auf Deutsch.

Starte mit diesem Auftrag.

> Ich möchte … für … . Kläre offene Fragen und liefere die vollständige SPEC.md mit Tests und Abnahmekriterien zur Freigabe.

Prüfe Umfang, Datenzugriffe und Nutzerwege. Gib den Text bewusst frei und kopiere ihn einmal zu GPT. Bei späteren Änderungen reicht der freigegebene Unterschied.

## 4 · GPT setzt um

Erstelle ein ChatGPT-Projekt gleichen Namens. Verbinde das Repo über GitHub oder gib die relevanten Dateien mit. Projektanweisung für GPT:

> Folge AGENTS.md. Nutze nur die freigegebene Spec. Melde fehlende Zugriffe sofort.

Ein Projektchat mit Repo-Kontext hat nicht automatisch Schreibzugriff oder eine VM. Wähle für den Auftrag in Codex Cloud das neue Repo und eine isolierte Umgebung. Übernimm den Auftrag manuell, falls der Projektchat ihn nicht starten kann. Gib nur benötigte Paketquellen frei.

> Setze diese freigegebene Spec nach AGENTS.md in einem PR um. Baue und starte die App in der Cloud, teste die Nutzerwege und liefere PR-Link, Commit-SHA und kurze Belege. [Spec einfügen]

Falls Codex nur einen Entwurf liefert, prüfe den Diff und wähle **Create PR**. Prüfe Änderungen an Workflows vor Ausführung besonders sorgfältig. Falls ein Connector keine Workflow-Dateien schreiben darf, übernimm den geprüften Diff im GitHub-Editor auf demselben Branch.

## 5 · Claude prüft unabhängig

Aktualisiere den Projektkontext. Ein Snapshot von main enthält den PR nicht. Kopiere PR-Link, Branch und aktuellen Head-SHA aus GitHub. Nutze für die Ausführung Claude Code im Web mit diesem Repo, soweit in deinem Pro-Konto verfügbar. Übergib bei getrennter Sitzung den Auftrag und die bestätigte Spec.

> Prüfe [PR] auf [Branch] bei [SHA] nach CLAUDE.md. Baue frisch, starte selbst und teste alle Nutzerwege. Liefere Befunde oder AKZEPTIERT mit SHA.

Fehlen Cloud-Zugang, Browser, Laufzeit oder Abo-Kontingent, bleibt die Prüfung **BLOCKIERT**. Warte auf das Kontingent oder führe die fehlenden Schritte selbst aus und kennzeichne sie als manuell. Das ist keine unabhängige Cloud-Abnahme durch Claude. Keine kostenpflichtigen Extras aktivieren.

## 6 · Fehler beheben

Halte den kurzen Bericht als PR-Kommentar fest, ohne vertrauliche Logs. Gib Codex nur die offenen Befunde.

> Behebe [Befunde] im selben PR, ergänze Regressionstests und wiederhole Build und Nutzerwege. Nenne neuen SHA und Ergebnisse.

Wiederhole Schritt 5 für den neuen Stand. Bei unklarer Spec entscheidest du vor dem nächsten Fix.

## 7 · Du mergst

- [ ] Aktueller PR-Head entspricht Claudes **AKZEPTIERT**-SHA.
- [ ] **verify** und weitere eingerichtete Checks sind grün. Tests und Build sind tatsächlich enthalten.
- [ ] Keine offenen Fehler, keine unerwarteten Rechte oder Secrets. Kritische Nutzerwege bei Bedarf selbst ausprobiert.

Dann **Squash and merge** und Branch löschen. Claudes Urteil im Chat ist keine formale GitHub-Freigabe. Für die nächste Funktion beide Projekte aktualisieren und bei Schritt 3 weiterarbeiten.
