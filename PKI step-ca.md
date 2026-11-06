---
title: Interne PKI (step-ca)
datum: 2026-11-03
autor: Kaylee Sachs (IT)
quelle: PKI-Handoff (2026-11)
status: In Betrieb – Grundaufbau, Integration offen
tags: [it-security, pki, step-ca, zertifikate, tls, docker, caddy, rdp]
---

# Interne PKI mit step-ca

> [!summary] Kernaussage
> Für interne Dienste gibt es eine eigene zweistufige PKI: eine **offline gehaltene Root CA** und eine **Intermediate CA** („Alkitronic Infrastructure CA“), die **step-ca** im Docker-Container betreibt. Zertifikate werden per **ACME** ausgestellt, künftig vor allem an **Caddy** als Reverse Proxy.
> CA und ACME laufen und sind getestet. **Offen:** Root-Verteilung per GPO, Backup, Restore-Test, Caddy, Richtlinien.
> Technik und Befehle: [[PKI step-ca Betrieb]]
>
> **Bewertung (2026-11-03):** Solide Grundlage. Vor der GPO-Verteilung fehlen aber Grenzen dafür, **wofür** die CA ausstellen darf. Siehe [[#Bewertung]].

## Zweck

- TLS-Zertifikate für interne Docker-Dienste (z. B. pgAdmin, n8n)
- Automatische Ausstellung per ACME, mit Caddy als Reverse Proxy
- Zertifikate für Windows Remote Desktop (RDP)
- Später ggf. weitere interne Infrastruktur

**Nicht** im Einsatz für Produktionsgeräte oder als Geräte-PKI.

## Architektur

```text
Alkitronic Root CA
Offline, passwortgeschützter privater Schlüssel
             |
             v
Alkitronic Infrastructure CA
Intermediate CA, betrieben durch step-ca
             |
             +-- Interne Webdienste
             +-- Docker-Dienste
             +-- Caddy per ACME
             +-- RDP-Zertifikate
             +-- Weitere Infrastruktur-Zertifikate
```

**Sicherheitsmodell**
- Der private Root-Key liegt **nicht** auf dem Docker-Host. Dort liegt nur das öffentliche Root-Zertifikat.
- Der private Intermediate-Key liegt passwortgeschützt im Docker-Volume von step-ca.
- step-ca lädt ihn beim Start über eine lokale Passwortdatei.
- Die CA ist nur im internen Netz erreichbar.

## DNS

- Neue Zone im AD-DNS: **`internal.alkitronic.com`**
  - primär, AD-integriert, Forward-Lookup
  - auf die DNS-Server der Domäne repliziert
  - **keine** dynamischen Updates
  - ergänzt durch eine Reverse-Lookup-Zone
- `pki.internal.alkitronic.com` → A-Record auf den Docker-Host
- Die bestehende Domäne `alkitronic.local` bleibt unverändert.

## Status (zum Handoff)

| Komponente | Status |
|---|---|
| AD-DNS-Zone `internal.alkitronic.com` | eingerichtet |
| Reverse-Lookup-Zone | eingerichtet |
| DNS-Record `pki.internal.alkitronic.com` | eingerichtet |
| Offline Root CA | erstellt und gesichert |
| Infrastructure Intermediate CA | erstellt und gesichert |
| Root-Key auf Docker-Host | nicht vorhanden |
| step-ca-Container | läuft (0.30.2) |
| Named Volume | `step_ca_data`, extern verwaltet |
| Health-Endpunkt | erfolgreich getestet |
| ACME-Endpunkt | erfolgreich getestet |
| Caddy-Integration | **in Betrieb 2026-11-06**, erster Dienst pgAdmin, siehe [[Caddy Reverse Proxy]] |
| GPO-Verteilung der Root CA | **ausgerollt 2026-11-03** (GPO „PKI – Alkitronic Root CA“, an die Domäne verknüpft, auf Test-PC geprüft) |
| Produktives Backup | noch einzurichten |
| Restore-Test | offen |
| Intermediate mit Name Constraints | **eingespielt und geprüft 2026-11-03**, alter Schlüssel vernichtet |
| CA-Policy + ACME-Vorlage | **aktiv und geprüft 2026-11-03** (Log bestätigt Ablehnung von `.local` per ACME) |
| Bootstrap-Verzeichnis, `/opt/pki/ca` | **entfernt 2026-11-03**, `root_ca.crt` liegt unter `/opt/pki/` auf `docker01` |
| Root-Key | war nie auf `docker01` (Aussage Kaylee 2026-11-03) |
| Root manuell auf Test-PC | importiert 2026-11-03, Kette Root → Intermediate → Leaf OK |

## Geplant: Caddy als Reverse Proxy

```text
Interner Client
      |
      v
Caddy auf Port 443
      +-- pgadmin.internal.alkitronic.com
      +-- n8n.internal.alkitronic.com
      +-- weitere interne Dienste
      |
      v  (Zertifikate per ACME)
step-ca auf Port 9000
```

- ACME-Endpunkt: `https://pki.internal.alkitronic.com:9000/acme/acme/directory`
- Caddy muss der Alkitronic Root CA vertrauen.
- Noch nicht Teil des Handoffs.

## Geplant: Vertrauen auf Windows

Das öffentliche `root_ca.crt` wird per Gruppenrichtlinie verteilt:

*Computerkonfiguration → Richtlinien → Windows-Einstellungen → Sicherheitseinstellungen → Richtlinien für öffentliche Schlüssel → Vertrauenswürdige Stammzertifizierungsstellen*

- Auf **Computerkonten**, damit auch Systemdienste, Browser und RDP vertrauen.
- Der private Root-Key wird **nie** verteilt.

## Geplant: RDP-Zertifikate

Ein RDP-Serverzertifikat braucht:
- den vollständigen DNS-Namen des Servers als Subject Alternative Name (Beispiel: `rdp-server01.internal.alkitronic.com`)
- Extended Key Usage *Server Authentication*
- den privaten Schlüssel auf dem jeweiligen Windows-Server
- eine gültige Kette zur Alkitronic Root CA

Automatische Ausstellung und Bindung sind noch nicht umgesetzt.

## Rollout Root-Zertifikat per GPO

**Vorher erledigen:**
- [x] Alle Kopien des alten Intermediate-Schlüssels vernichten (erledigt 2026-11-03)
- [x] ACME-Provisioner auf `*.internal.alkitronic.com` beschränken (erledigt 2026-11-03: CA-Policy + ACME-Vorlage) ([[PKI step-ca Betrieb#Policy in step-ca]])
  - 2026-11-03: Policy für ACME und JWK in `ca.json` eingetragen. JWK-Tests wie erwartet, zweite Ebene (`a.b.internal…`) ist erlaubt. **Aber:** ACME hat trotz Policy ein Zertifikat für `test.alkitronic.local` ausgestellt. Ursache: Das selbst betriebene step-ca kennt nur eine Policy für die ganze CA, `policy` am Provisioner wird ignoriert. Neuer Ansatz (CA-Policy + ACME-Vorlage) siehe Betriebshandbuch, getestet und wirksam. Interne Dienste deshalb immer genau eine Ebene unter `internal.alkitronic.com` benennen.
- [x] Zone `internal.alkitronic.com` (erledigt 2026-11-03): Recht „Authentifizierte Benutzer – Alle untergeordneten Objekte erstellen“ entfernen (DNS-Manager → Zone → Eigenschaften → Sicherheit → Erweitert)
  - Nur auf dieser Zone, **nicht** auf `alkitronic.local`: dort registrieren sich die Rechner per dynamischem Update selbst.
  - Admins verlieren nichts: Domänen-Admins, Organisations-Admins und DnsAdmins haben eigene Einträge mit Vollzugriff. Vorher prüfen, dass das eigene Admin-Konto in einer dieser Gruppen ist. „Authentifizierte Benutzer“ behält Lesen. Das ebenfalls vorhandene Recht „dnsZoneScopeContainer-Objekte erstellen“ auch entfernen (geringes Risiko, aber unnötig). Sind die Einträge vom übergeordneten Container geerbt: auf der Zone die Vererbung deaktivieren (in explizite Rechte umwandeln), **nicht** den Container ändern.
  - Hintergrund: ACME prüft nur, ob ein Name auf den Anfragenden zeigt. Das ist nur so vertrauenswürdig wie das DNS. Darum: nur Admins legen Namen an, und ACME nur für die Zone ohne Selbstregistrierung.

**Status:** ausgerollt 2026-11-03.

**Ablauf:**
1. GPMC: neue GPO **„PKI – Alkitronic Root CA“**, an die Domäne verknüpfen (Clients **und** Server brauchen die Root).
2. Bearbeiten: *Computerkonfiguration → Richtlinien → Windows-Einstellungen → Sicherheitseinstellungen → Richtlinien für öffentliche Schlüssel → Vertrauenswürdige Stammzertifizierungsstellen* → Rechtsklick → Importieren → `root_ca.crt`.
3. Sicherheitsfilterung zuerst nur auf den Test-PC: „Authentifizierte Benutzer“ entfernen, Computerkonto des Test-PCs hinzufügen. Unter Delegierung muss „Domänencomputer“ weiterhin **Lesen** haben, sonst wird die GPO nicht angewendet.
4. Auf dem Test-PC die manuell importierte Root entfernen, `gpupdate /force`, in `certlm.msc` prüfen, ob die Root wieder erscheint, Browser-Test wiederholen.
5. Sicherheitsfilterung auf „Authentifizierte Benutzer“ zurücksetzen.

**Prüfen ohne Adminrechte** (`gpresult /scope computer` braucht Admin):
```powershell
Get-ChildItem Cert:\LocalMachine\Root | Where-Object Subject -like "*Alkitronic*"
Get-ChildItem HKLM:\SOFTWARE\Policies\Microsoft\SystemCertificates\Root\Certificates   # nur per GPO verteilte Roots
```

**Hinweise:**
- **Nicht** per `certutil -dspublish` ins AD bzw. in den NTAuth-Speicher veröffentlichen. Die GPO berührt NTAuth nicht.
- Firefox: übernimmt die Windows-Roots, falls nötig per Firefox-Richtlinie `Certificates → ImportEnterpriseRoots`.
- Nicht abgedeckt: Geräte außerhalb der Domäne (MCS, Handys, künftig Intune-Geräte), Container, Java-Truststores.

## Sicherheitsregeln

- Der private Root-Key bleibt offline und kommt nie ins Docker-Volume.
- Docker-Zugriff gilt als privilegierter Zugriff auf die CA.
- Das CA-Volume wird nie ohne verifiziertes Backup gelöscht.
- Intermediate-Key und Passwortdatei kommen nie in Git.
- CA-Backups sind verschlüsselt und zugriffsbeschränkt.
- Kein ungeprüftes Upgrade von 0.30.2.
- Das öffentliche Root-Zertifikat darf verteilt werden, der private Root-Key niemals.
- Nach Änderungen an `ca.json` die JSON-Syntax vor dem Neustart prüfen.
- Änderungen an CA-Policies und Zertifikatslaufzeiten dokumentieren.

## Offene Aufgaben (aus dem Handoff)

- [x] Root-Zertifikat per Gruppenrichtlinie verteilen (2026-11-03)
- [ ] Verschlüsseltes Backup des Named Volumes einrichten
- [ ] Restore-Verfahren testen und dokumentieren
- [x] Caddy installieren und mit dem internen ACME-Endpunkt verbinden (2026-11-06)
- [x] Erstes Zertifikat für einen internen Docker-Dienst ausstellen (pgAdmin, 2026-11-06)
- [ ] Laufzeiten für Serverzertifikate festlegen
- [ ] Renewal-Verhalten testen
- [x] Zertifikatsrichtlinien für `internal.alkitronic.com` definieren (CA-Policy + ACME-Vorlage, 2026-11-03)
- [ ] RDP-Zertifikatsprozess definieren
- [ ] Monitoring für Containerstatus und Zertifikatsablauf einrichten (siehe [[Monitoring]])
- [ ] Verantwortlichkeiten für Root- und Intermediate-Schlüssel dokumentieren
- [ ] Upgrade- und Rollback-Prozess für step-ca dokumentieren
- [x] Bootstrap-Verzeichnis und doppelte Kopien des Intermediate-Keys entfernen (erledigt 2026-11-03)
- [ ] IST-Stand in alkiINFRA nachtragen (Docker-Host, Container, DNS-Zone), sobald die Wartung beendet ist

---

## Bewertung

*Stand 2026-11-03, auf Basis des Handoffs. Nicht selbst geprüft, da alkiINFRA in Wartung ist.*

### Gesamturteil

Ein **sauberer, gut dokumentierter Grundaufbau**: zweistufig, Root offline, Version festgelegt, Volume gegen versehentliches Löschen geschützt, IST und Offenes klar getrennt. Das ist mehr, als in vielen KMU üblich ist.

Gegenüber der in [[Monitoring#TLS für das Webinterface]] abgelehnten **AD-CS**-CA entfällt das größte Risiko: step-ca steht nicht im NTAuth-Speicher des AD. Seine Zertifikate taugen also nicht zur Anmeldung an der Domäne, die Angriffe ESC1/ESC4/ESC8 gibt es hier nicht. **Wichtig:** Die Root darf auch künftig nie per `certutil -dspublish … NTAuthCA` veröffentlicht werden.

**Aber:** Mit der GPO-Verteilung vertraut jeder Firmen-PC dieser CA **für jede beliebige Domain**, auch für `login.microsoftonline.com` oder die Hausbank. Im Moment begrenzt nichts Technisches, wofür die CA ausstellt, und der Schlüssel liegt zusammen mit seinem Passwort auf einem Docker-Host. Das ist die Hauptschwäche. Sie lässt sich **jetzt** am günstigsten beheben, weil noch keine produktiven Zertifikate existieren.

### Was gut ist

- Root offline, Intermediate operativ. Bei Verlust des Intermediate kann die Root ein neues signieren, ohne dass alle Clients neu vertrauen müssen.
- Eigene Subdomain einer **echten, eigenen** Domain (`internal.alkitronic.com`) statt `.local`. Das ist eindeutig und zukunftssicher.
- Zone ohne dynamische Updates.
- Version festgelegt, Upgrade-Checkliste vorhanden.
- Externes Volume, Backup- und Restore-Ablauf beschrieben, „Backup erst nach Restore-Test belastbar“.
- Risiko „Docker-Admin = CA-Admin“ ist ehrlich benannt.
- Ketten- und Schlüsselprüfung dokumentiert.

### Risiken und Empfehlungen

| # | Thema | Risiko | Empfehlung | Prio |
|---|---|---|---|---|
| 1 | **Keine Namensbeschränkung** (soweit bekannt) | Wer Intermediate-Key und Passwortdatei erbeutet, kann gültige Zertifikate für **jede** Website ausstellen. Alle Firmen-PCs vertrauen ihnen (Man-in-the-Middle). Key und Passwort liegen zusammen: im Volume, im Backup und noch im Bootstrap-Verzeichnis. | Intermediate von der Offline-Root **mit Name Constraints** neu ausstellen: nur `internal.alkitronic.com`, `alkitronic.local` und die internen IP-Netze. Windows, Edge, Chrome und Firefox setzen das durch. Vorher prüfen, ob Root oder Intermediate schon Beschränkungen haben. Vorlage: [[PKI step-ca Betrieb#Name Constraints für das Intermediate]] | **Hoch, vor GPO** |
| 2 | **ACME ohne Einschränkung** | Jeder im internen Netz kann Zertifikate anfordern. Geprüft wird nur, ob der Name auf den Anfragenden zeigt. In AD-integrierten Zonen dürfen standardmäßig **alle authentifizierten Benutzer neue DNS-Einträge anlegen** (per LDAP, unabhängig von „keine dynamischen Updates“). Ein beliebiger Domänenbenutzer könnte so z. B. `sage.internal.alkitronic.com` anlegen und ein gültiges Zertifikat dafür bekommen. Dazu kommt das flache Netz mit Privatgeräten ([[Offene Themen Onboarding#8. Privatgeräte im Firmen-WLAN]]). | Policy in step-ca: ACME nur für `*.internal.alkitronic.com`. Port 9000 nur für Caddy-Host und Admin-PCs freigeben (Clients brauchen die CA zum Prüfen nicht). Rechte auf der Zone prüfen und „Authentifizierte Benutzer – Alle untergeordneten Objekte erstellen“ entfernen. Optional ACME nur mit External Account Binding (EAB). | **Hoch, vor GPO** |
| 3 | **Port 9000 auf allen Interfaces** | Docker umgeht die Host-Firewall (ufw/firewalld). „Nur intern erreichbar“ hängt allein an der LANCOM. | Regeln in der `DOCKER-USER`-Kette oder an eine IP binden (`"<host-ip>:9000:9000"`). Läuft Caddy auf demselben Host: gemeinsames Docker-Netz, Port nur für Admins veröffentlichen. | Hoch |
| 4 | **Schlüsselkopien außerhalb des Volumes** | `/opt/pki/ca` und `/opt/pki/bootstrap` enthalten noch Intermediate-Key und Passwortdatei. Unklar ist, wo die Root erzeugt und das Intermediate signiert wurde. Lag `root_ca.key` je auf dem Docker-Host? | Nach dem ersten verschlüsselten Backup löschen (`shred`). Host nach Schlüsseldateien durchsuchen, Shell-History prüfen. Klären, wo die Root erstellt wurde. Prüfbefehle: [[PKI step-ca Betrieb#Bestandsaufnahme]] | Hoch, schnell |
| 5 | **CA auf einem Mehrzweck-Docker-Host** | Laufen n8n, pgAdmin usw. auf demselben Host, wird jeder kompromittierte Dienst mit Host- oder Docker-Zugriff zum CA-Kompromiss. n8n ist als Automatisierungsplattform mit vielen Zugangsdaten ein beliebtes Ziel. | Am besten eigene kleine VM nur für step-ca. Mindestens: kein Container bekommt `/var/run/docker.sock`, Docker-/root-Zugang nur für die IT, Admin-Zugänge in Bitwarden. Langfristig Schlüssel in TPM oder YubiKey (step-ca unterstützt das). | Mittel |
| 6 | **JWK-Provisioner `it@alkitronic.com`** | Wer dessen Passwort kennt, stellt über die API **ohne Namensprüfung** Zertifikate aus. `step ca init` nimmt dafür standardmäßig dasselbe Passwort wie für die (temporären) CA-Schlüssel. Im Handoff steht nicht, wo es liegt. | Passwort klären, in Bitwarden (IT) ablegen. Per Policy auf erlaubte Namen beschränken (hier ggf. zusätzlich `alkitronic.local` für RDP). Entfernen, falls nicht gebraucht. | Mittel |
| 7 | **Kein Backup** | Volume weg = neues Intermediate, alle Zertifikate neu. Kein Totalverlust, da die Root offline gesichert ist. | Archiv vor dem Verlassen des Hosts verschlüsseln (z. B. `age`), ins zentrale Backup aufnehmen (MCS), Restore-Test. Gehört zu [[Offene Themen Onboarding#5. Notfallplan und Desasterplan]]. | Hoch |
| 8 | **Sperrung und Laufzeiten** | step-ca hat kein OCSP, CRL ist standardmäßig aus. Standardlaufzeit 24 h. Für Caddy ideal, für manuelle Zertifikate (RDP) unpraktisch. Die Versuchung ist groß, die Laufzeit global auf ein Jahr zu setzen. Ein kompromittiertes Intermediate lässt sich nicht sperren (keine CRL der Root). | ACME (Caddy): kurze Laufzeiten beibehalten. Manuelle Zertifikate über einen eigenen Provisioner mit begrenzter Laufzeit (z. B. max. 90 Tage). Notfallablauf „Intermediate kompromittiert“ festhalten: Root aus der GPO entfernen, neue Root und neues Intermediate. | Mittel |
| 9 | **Vertrauen außerhalb der Domäne** | Nur Domänen-PCs bekommen die Root per GPO. Handys, MCS-Geräte, künftige reine Intune-Geräte, Container (z. B. n8n ruft interne HTTPS-Dienste auf) und Java-Programme mit eigenem Truststore vertrauen nicht. | Bei der Intune-Umstellung die Root per Profil „Vertrauenswürdiges Zertifikat“ verteilen. In Containern die Root ins Truststore einbinden. | Mittel (Planung) |
| 10 | **Kein Monitoring** | Ablauf von Intermediate oder Root, Ausfall des Containers fallen erst auf, wenn Dienste brechen. | In [[Monitoring]] aufnehmen: Health-Endpunkt, Ablaufdatum Intermediate/Root, Zertifikate der Dienste (Zabbix Agent 2 `web.certificate.get`). | Mittel |
| 11 | **Updates** | Das Festlegen der Version ist richtig, dann muss aber jemand Sicherheitsupdates aktiv verfolgen. | Release-Feed von step-ca auf GitHub abonnieren. Image zusätzlich per Digest festlegen. | Niedrig |

### RDP: Nutzen kleiner als erwartet

- Die Clients verbinden sich per Kerberos auf `terminal01.alkitronic.local` ([[RDP Single Sign-On Terminal01]]). Kerberos weist dabei schon die Identität des Servers nach, eine Zertifikatswarnung erscheint dann normalerweise nicht.
- Ein Zertifikat aus der PKI hilft vor allem bei Verbindungen per IP, von Geräten außerhalb der Domäne (MCS, künftig reine Entra-Geräte) und für die Signatur von `.rdp`-Dateien ([[RemoteApp SAGE]]).
- Das Zertifikat muss den Namen enthalten, **mit dem verbunden wird**, für Terminal01 also `terminal01.alkitronic.local`. Den Namen muss die Namensbeschränkung (1) erlauben.
- Ohne AD CS gibt es keine automatische Zertifikatsregistrierung in Windows. Möglich wäre z. B. win-acme gegen den eigenen ACME-Server oder `step` CLI mit geplanter Aufgabe.
- **Vorschlag:** RDP-Zertifikate zurückstellen, bis es einen konkreten Bedarf gibt.

### Verhältnis zur Monitoring-Entscheidung

In [[Monitoring#TLS für das Webinterface]] war Let's Encrypt (DNS-01) unter `int.alkitronic.com` statt einer eigenen CA entschieden. Die Begründung dort (NTAuth, ESC-Angriffe) betrifft **AD CS**, nicht step-ca. Was für Let's Encrypt spricht, bleibt aber: Das Zertifikat gilt ohne Root-Verteilung auf jedem Gerät, auch auf Handys und bei MCS.

**Vorschlag:**
- Dienste, die nur Firmen-PCs nutzen (pgAdmin, n8n) → step-ca über Caddy. Interne Namen landen dabei auch nicht in den öffentlichen CT-Logs.
- Dienste, die auch Handys oder Externe aufrufen (z. B. Zabbix-Alarme auf dem Handy) → weiter Let's Encrypt oder Root auch dorthin verteilen.
- **Eine** Subdomain verwenden: `internal.alkitronic.com` (statt zusätzlich `int.`).

### Empfohlene Reihenfolge

1. **Bestandsaufnahme:** Laufzeiten und Schlüsseltyp von Root und Intermediate, vorhandene Name Constraints, wo die Root erstellt wurde, wer Zugang hat, JWK-Passwort, was sonst auf dem Docker-Host läuft.
2. **Vor der GPO-Verteilung:** Name Constraints (1), Policy und Netzfreigabe (2, 3), Zonenrechte (2).
3. **Backup und Restore-Test**, danach Bootstrap-Kopien löschen (4, 7).
4. **GPO-Verteilung**, zuerst auf einen Test-PC.
5. **Caddy** und erster Dienst, Monitoring (10).
6. RDP nur bei Bedarf.

### Zu klären

- Docker-Host ist `docker01`. Was läuft dort noch, wer hat root- bzw. Docker-Rechte?
- Wer hat die PKI aufgebaut, wer betreibt sie (intern oder MCS)?
- Laufzeit und Schlüsseltyp von Root und Intermediate?
- Wo liegt der Root-Key offline (Medium, Anzahl Kopien), wo die Passphrase, wer hat Zugriff?
- ~~Wurde die Root auf dem Docker-Host erzeugt?~~ Nein, der Root-Key war nie auf `docker01`. Root und Intermediate wurden mit `step` auf einem Windows-Rechner erstellt.
- Wo liegt das Passwort des JWK-Provisioners?
