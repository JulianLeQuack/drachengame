# Codex · Umsetzung
- Lies SPEC.md und den relevanten Code. Fehlt die freigegebene Spec, stoppe und frage gezielt. Keine stillen Produktentscheidungen.
- Arbeite im Feature-Branch. Im ersten PR die freigegebene Spec übernehmen, SPEC_PENDING entfernen und scripts/check.sh durch echte Installation aus Lockfile, Tests und Build (soweit anwendbar) ersetzen. Fehler weitergeben. Startbefehle in SPEC.md ergänzen.
- Ergänze nur nötige Stack-Checks und passende Dependabot-Einträge. CI ohne Secrets, Schreibrechte, kostenpflichtige Dienste oder KI. Einzige Ausnahme für Schreibrechte gemäß SPEC.md ist contents: write im Merge-Workflow release.yml. Actions auf volle Commit-SHAs pinnen.
- In frischer Cloud-Umgebung bash scripts/check.sh ausführen. App starten und Nutzerwege mit Testdaten ausführen, bei UI im Browser. Keine Produktivdaten. Fehlende Möglichkeiten als BLOCKIERT melden.
- Ein PR. Berichte kurz je ID Soll/Ist, Beleg, getesteten Stand und offene Punkte. Nach Review nur Befunde beheben, Regressionstest ergänzen, erneut prüfen und denselben PR aktualisieren. Keine Abnahmekriterien abschwächen. Nie selbst mergen.
