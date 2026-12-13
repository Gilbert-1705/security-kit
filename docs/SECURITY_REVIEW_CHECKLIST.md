# Security- und Veröffentlichungsreview

## Auftrag

Führe einen vollständigen, unabhängigen Review des aktuellen Repository-Zustands durch. Ziel ist die Entscheidung, ob das Projekt für ein öffentliches GitHub-Repository geeignet ist.

Arbeite read-only, sofern keine konkrete Änderung beauftragt wurde. Keine Commits, Pushes, Releases, Sichtbarkeitsänderungen oder History-Rewrites.

## Phase 0 – Scope und Kontext

- [ ] Projektzweck und Zielgruppe verstanden
- [ ] Sprache, Frameworks, Build-System und Laufzeitumgebung identifiziert
- [ ] Repository-Root und relevante Unterprojekte identifiziert
- [ ] Git-Status, Branch, Remotes und Staging Area geprüft
- [ ] Dienstliche oder fremde Inhalte ausgeschlossen bzw. als ungeklärt markiert
- [ ] Externe Dienste, Telemetrie und Datenflüsse identifiziert

## Phase 1 – Privacy und Secrets

- [ ] Getrackte Dateien geprüft
- [ ] Staging Area geprüft
- [ ] Git-Historie aller erreichbaren Branches/Tags geprüft
- [ ] Gitleaks ausgeführt
- [ ] Konfigurationsdateien und Beispieldaten geprüft
- [ ] Logs, Dumps, Backups, Datenbanken und Support-Dateien geprüft
- [ ] Screenshots, Bilder, PDFs und Dokumente geprüft
- [ ] Private IPs, interne Hostnamen, Domains und URLs bewertet
- [ ] Namen, E-Mail-Adressen, Benutzerkennungen und sonstige personenbezogene Daten bewertet
- [ ] Lizenzschlüssel, Zertifikate und private Schlüssel ausgeschlossen
- [ ] Scanner-Ausnahmen und Allowlist-Regeln kritisch geprüft

Keine Secret-Werte in diesen Bericht übernehmen. Bei möglicher Offenlegung: Status BLOCKED und Rotation/Widerruf empfehlen.

## Phase 2 – Application Security

- [ ] Authentifizierung und Autorisierung
- [ ] Eingabevalidierung und Ausgabe-Encoding
- [ ] Injection-Risiken
- [ ] XSS/CSRF/SSRF/Path Traversal, soweit relevant
- [ ] Datei-Uploads und Dateizugriffe
- [ ] Kryptografie und Secrets Handling
- [ ] TLS und Netzwerkkommunikation
- [ ] Fehlerbehandlung und Logging
- [ ] Berechtigungen und Least Privilege
- [ ] Container-, IaC- und Deployment-Konfiguration
- [ ] Trivy ausgeführt
- [ ] Semgrep oder sprachspezifische statische Analyse ausgeführt

## Phase 3 – Dependencies und Supply Chain

- [ ] Direkte und transitive Abhängigkeiten identifiziert
- [ ] Lockfiles vorhanden und konsistent
- [ ] Bekannte Schwachstellen geprüft
- [ ] Veraltete oder nicht gepflegte Komponenten bewertet
- [ ] Unnötige Abhängigkeiten identifiziert
- [ ] Lizenzkompatibilität geprüft
- [ ] GitHub Actions und Drittanbieter-Workflows geprüft
- [ ] Actions möglichst auf vollständige Commit-SHAs gepinnt
- [ ] Workflow-Berechtigungen minimal
- [ ] Keine privilegierten Workflows mit ungeprüftem Fork-Code

## Phase 4 – Qualität und Tests

- [ ] Build erfolgreich
- [ ] Tests erfolgreich
- [ ] Linter/Formatter erfolgreich
- [ ] Fehler- und Randfälle bewertet
- [ ] Keine Debug-Ausgaben oder Test-Secrets
- [ ] Dokumentation entspricht dem tatsächlichen Verhalten
- [ ] Installations- und Update-Anleitung geprüft

Nicht ausgeführte Tests ausdrücklich als NOT RUN markieren und begründen.

## Phase 5 – Open-Source-Readiness

- [ ] README mit Zweck, Features, Voraussetzungen und Installation
- [ ] LICENSE vorhanden und beabsichtigte Lizenz geklärt
- [ ] SECURITY.md vorhanden
- [ ] CONTRIBUTING.md sinnvoll, falls Beiträge erwünscht
- [ ] .gitignore geprüft
- [ ] Beispielkonfigurationen enthalten nur synthetische Platzhalter
- [ ] Keine internen URLs, IPs, Namen oder Betriebsinformationen
- [ ] Screenshots und Beispieldaten freigegeben
- [ ] Unterstützte Versionen und bekannte Einschränkungen dokumentiert
- [ ] Drittanbieter-Lizenzen und Notices berücksichtigt

## Phase 6 – GitHub-Einstellungen

- [ ] Repository zunächst privat
- [ ] Branch Protection / Ruleset für Default Branch
- [ ] Pull Request und Status Checks erforderlich, soweit sinnvoll
- [ ] Actions-Default-Permissions auf read-only
- [ ] Secret scanning / Push protection aktiviert, soweit verfügbar
- [ ] Dependabot Alerts und Updates aktiviert
- [ ] Veröffentlichungs- und Release-Rechte bewusst beschränkt
- [ ] Keine unnötigen Repository-Secrets

## Ergebnisbericht

### 1. Zusammenfassung
Projekt:
Commit:
Branch:
Review-Datum:
Reviewer:
Review-Scope:

### 2. Gate-Entscheidung
Status: BLOCKED | REVIEW REQUIRED | READY FOR MANUAL APPROVAL

Begründung:

### 3. Tool-Ergebnisse

| Tool | Version | Status | Bemerkung |
|---|---|---|---|
| Gitleaks | | PASS / FAIL / NOT RUN | |
| Trivy | | PASS / FAIL / NOT RUN | |
| Semgrep | | PASS / FAIL / NOT RUN | |
| Tests | | PASS / FAIL / NOT RUN | |
| Build | | PASS / FAIL / NOT RUN | |
| Dependency Review | | PASS / FAIL / NOT RUN | |

### 4. Befunde

Für jeden Befund:

- ID:
- Severity:
- Status: confirmed / potential / false positive
- Datei und Zeile:
- Beschreibung:
- Auswirkung:
- Evidenz (redigiert):
- Konkrete Abhilfe:
- Verifikation nach Behebung:

### 5. Nicht geprüfte Bereiche
Bereich, Grund und verbleibendes Risiko.

### 6. Offene Maßnahmen
Priorisierte Liste mit Verantwortlichkeit und Akzeptanzkriterium.

### 7. Veröffentlichungsempfehlung
BLOCKED / REVIEW REQUIRED / READY FOR MANUAL APPROVAL

Manuelle Freigabe durch den Eigentümer bleibt zwingend.
