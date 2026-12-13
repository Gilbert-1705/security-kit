# GitHub Security Kit – Anleitung (Deutsch)

Wiederverwendbares Sicherheits- und Review-Grundgerüst für öffentliche GitHub-Repositories. Englische Kurzfassung und Dateiübersicht: [README.md](../README.md). Die zu kopierenden Dateien liegen in `template/`, Zusätze für Prusa-Connect-Local-Erweiterungen in `profiles/pcl/`.

## Enthalten

- `docs/GLOBAL_SECURITY_INSTRUCTIONS.md`: dauerhafte Anweisung für Claude Projects
- `docs/SECURITY_REVIEW_CHECKLIST.md`: verbindlicher Review-Ablauf und Berichtsschema
- `template/.gitignore`: generische Ausschlussregeln als Startpunkt
- `template/SECURITY.md`: Sicherheitsrichtlinie mit GitHub Private Vulnerability Reporting
- `template/.pre-commit-config.yaml`: Gitleaks vor jedem Commit
- `.github/workflows/reusable-security.yml`: zentraler CI-Workflow (Gitleaks, Trivy, Semgrep), den jedes Projekt aufruft
- `.github/workflows/reusable-commit-messages.yml`: zentrale Prüfung, lehnt `Claude-Session`-Trailer in Pull Requests ab
- `template/.github/workflows/security.yml` und `commit-messages.yml`: kurze Aufrufer, per Commit-SHA auf ein Kit-Release festgelegt
- `template/.github/dependabot.yml`: wöchentliche Actions-Updates mit 7 Tagen Wartezeit (weitere Ökosysteme nur bei Bedarf)
- `template/scripts/security-review.sh`: lokaler Security-Scan für macOS/Linux
- `scripts/check-drift.sh`: vergleicht ein Repository mit `template/`
- `scripts/install-tools-macos.sh`: installiert die Scanner, Semgrep in der festgelegten Version

## 1. Claude Desktop einrichten (Chat-Modus)

Bevorzugte Variante, sofern Projects in deinem Chat-Bereich verfügbar sind:

1. Ein Claude Project für die allgemeine Softwareentwicklung anlegen, z. B. `Open Source Development`.
2. `docs/GLOBAL_SECURITY_INSTRUCTIONS.md` öffnen und den gesamten Inhalt in **Project Instructions** einfügen.
3. `docs/SECURITY_REVIEW_CHECKLIST.md` in die Project Knowledge hochladen.
4. Für jedes Repository einen eigenen Chat in diesem Project verwenden.

Falls Projects in deiner Desktop-Chat-Oberfläche nicht angeboten werden, lege das Chat-Project über Claude im Web an oder füge die `GLOBAL_SECURITY_INSTRUCTIONS.md` zu Beginn jedes neuen Chats als Kontext ein. Die Datei `SECURITY_REVIEW_CHECKLIST.md` kannst du bei jedem Review anhängen.

Wichtig: Standard-Chat führt das lokale Scan-Skript nicht automatisch aus. Starte `scripts/security-review.sh` separat im Terminal und stelle Claude anschließend die Scanner-Ergebnisse sowie den relevanten, bereinigten Quellcode zur Review bereit. Alternativ kannst du eine unterstützte GitHub-Verbindung verwenden, sofern sie in deinem Claude-Konto verfügbar ist.

Claude Projects und Chat-Anweisungen sind keine technische Sicherheitsgrenze. Lade niemals dienstliche, personenbezogene oder vertrauliche Daten in einen externen KI-Dienst, nur weil die Anweisung deren Veröffentlichung verbietet. Beachte Datenschutz- und Nutzungsbedingungen deines Arbeitgebers.

## 2. Lokales Repository vorbereiten

Kopiere den Inhalt von `template/` in die Wurzel eines Projekts (`cp -R template/. /pfad/zum/repo/`) und passe danach an:

- `.gitignore`: projektspezifische Regeln unter den Basisregeln ergänzen
- `SECURITY.md`: den `REPLACE`-Hinweis durch die Secrets des Projekts ersetzen
- `.github/dependabot.yml`: nur tatsächlich genutzte Ökosysteme ergänzen, jeweils mit `cooldown`
- Für PCL-Erweiterungen zusätzlich `profiles/pcl/` (siehe dortiges README)

Die `.gitignore` ist nur ein Basisschutz. Sie verhindert nicht, dass bereits getrackte Dateien weiter versioniert werden. Prüfe `git status` und `git ls-files` zusätzlich. Anschließend mit `scripts/check-drift.sh /pfad/zum/repo` prüfen, ob das Repository dem Kit entspricht.

Die CI-Prüfungen laufen zentral aus diesem Repository. Die Aufrufer im Projekt sind per Commit-SHA festgelegt; Updates kommen als Dependabot-PR im Projekt und werden dort geprüft und gemergt. Unter **Settings → Actions → General** muss das Projekt `Gilbert-1705/security-kit/.github/workflows/*` erlauben. Die Pflicht-Checks heißen dann `security / Secret, dependency and SAST scans` und `commit-messages / No session links in commit messages`.

## 3. Werkzeuge auf macOS installieren

Mit Homebrew:

```bash
scripts/install-tools-macos.sh
```

Das Skript installiert per Homebrew `git gitleaks trivy pre-commit pipx` und Semgrep isoliert über pipx, und zwar in derselben Version wie im Workflow. Falls `semgrep` danach nicht im PATH liegt, öffne ein neues Terminal oder ergänze den von pipx angezeigten Binärpfad.

Versionen prüfen:

```bash
git --version
gitleaks version
trivy --version
semgrep --version
pre-commit --version
```

## 4. Pre-Commit-Hook aktivieren

Im jeweiligen Repository:

```bash
pre-commit install
pre-commit run --all-files
```

Der Gitleaks-Hook prüft Änderungen vor dem Commit. Er ist eine zusätzliche Barriere, kein Ersatz für den vollständigen Scan der Git-Historie.

## 5. Lokalen vollständigen Scan ausführen

```bash
chmod +x scripts/security-review.sh
./scripts/security-review.sh
```

Der Scan prüft Git-Historie, Dateien, Abhängigkeiten und statische Code-Muster, soweit die installierten Scanner und erkannten Projektdateien dies unterstützen. Trivy/ Semgrep können je nach Projekt zusätzliche Konfiguration benötigen.

Ein Scanner kann Fehlalarme oder übersehene Befunde haben. Prüfe Ergebnisse fachlich. Unterdrücke Befunde niemals pauschal.

## 6. GitHub konfigurieren

Nach dem Anlegen des Repositories:

1. Repository zunächst **Private** erstellen.
2. Dateien und Workflow hinzufügen.
3. Unter **Settings → Actions → General** `GITHUB_TOKEN` standardmäßig auf `Read repository contents permission` begrenzen.
4. Drittanbieter-Actions nur aus vertrauenswürdigen Quellen verwenden und möglichst auf vollständige Commit-SHAs pinnen.
5. Unter **Settings → Branches / Rulesets** Schutz für `main` einrichten: Pull Request erforderlich, mindestens ein Review (bei Solo-Projekten entsprechend bewusst abwägen), Status-Checks erforderlich.
6. Dependabot für Actions und Paketabhängigkeiten aktivieren.
7. Secret scanning und Push protection aktivieren, sofern für das Repository verfügbar.
8. Erst nach erfolgreichem Review und manueller Prüfung auf Public umstellen.

Der zentrale Workflow pinnt die Checkout-Action auf einen vollständigen Commit-SHA und die Gitleaks-/Trivy-Container auf unveränderliche Image-Digests. Semgrep ist auf eine konkrete Paketversion festgelegt. Maschinelle Scanner-Berichte werden nur temporär auf dem Runner abgelegt und nicht als öffentliche Artefakte hochgeladen, damit potenziell sensible Fundstellen nicht unnötig in CI-Artefakten landen. Prüfe Versionen und Digests regelmäßig und aktualisiere sie kontrolliert.

## 7. Wichtige Grenzen

- Ein Secret, das bereits committed oder gepusht wurde, kann in der Git-Historie verbleiben.
- Bei einer möglichen Offenlegung Zugangsdaten sofort widerrufen/rotieren. Danach ggf. Git-Historie bereinigen.
- `gitignore` schützt keine bereits getrackten Dateien.
- Ein erfolgreicher CI-Lauf ist keine Sicherheitsgarantie.
- CI-Workflows führen fremden Code aus. Keine Secrets an Pull Requests aus Forks geben und keine privilegierten Trigger wie `pull_request_target` mit ungeprüftem PR-Code kombinieren.
- Der Workflow veröffentlicht nichts und erstellt keine Releases.
- Führe keine Scans gegen fremde Systeme ohne ausdrückliche Berechtigung durch.

## 8. Vor jeder Veröffentlichung

- Repository zunächst privat halten.
- `git status`, `git diff --check`, `git diff --cached` und Git-Historie prüfen.
- Vollständigen lokalen Scan ausführen.
- Claude-Review anhand `SECURITY_REVIEW_CHECKLIST.md` durchführen.
- GitHub Actions erfolgreich abwarten.
- Alle Findings bewerten und beheben.
- Manuell prüfen, ob Dateien, Demos, Screenshots, Logs und Beispieldaten veröffentlichbar sind.
- Erst dann explizit auf Public umstellen bzw. veröffentlichen.
