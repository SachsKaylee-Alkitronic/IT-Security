---
title: Interne PKI (step-ca)
datum: 2026-11-06
autor: Kaylee Sachs (IT)
status: In Betrieb
tags: [it-security, pki, step-ca, zertifikate, tls, docker, caddy, rdp]
---

# Interne PKI mit step-ca

> [!summary] Kernaussage
> alkitronic betreibt eine eigene zweistufige PKI für interne Dienste: eine **offline gehaltene Root CA** und eine **Intermediate CA** („Alkitronic Infrastructure CA“), die **step-ca** als Docker-Container auf `docker01` betreibt.
> Alle Domänenrechner vertrauen der Root per GPO. Zertifikate für Webdienste holt **Caddy** automatisch per ACME ([[Caddy Reverse Proxy]]).
> Die CA darf nur für `internal.alkitronic.com` und `alkitronic.local` ausstellen, technisch erzwungen durch Name Constraints im Intermediate.
> Technik und Befehle: [[PKI step-ca Betrieb]]

## Zweck

- TLS-Zertifikate für interne Webdienste hinter Caddy (z. B. pgAdmin)
- Manuelle Zertifikate durch Admins, z. B. künftig für RDP
- Später ggf. weitere interne Infrastruktur

**Nicht** im Einsatz für Produktionsgeräte, Benutzer- oder Geräteanmeldung.

## Architektur

```text
Alkitronic Root CA
  offline, privater Schlüssel nie auf docker01
             |
             v
Alkitronic Infrastructure CA
  Intermediate, step-ca auf docker01
  Name Constraints: nur internal.alkitronic.com und alkitronic.local, keine IP-Adressen
             |
             +-- ACME (Provisioner "acme")              -> Caddy -> *.internal.alkitronic.com
             +-- JWK  (Provisioner "it@alkitronic.com") -> manuell durch Admins
```

## Komponenten

| Komponente | Stand |
|---|---|
| **Root CA** | „Alkitronic Root CA“. Mit `step` auf einem Windows-Rechner erstellt, privater Schlüssel offline und passwortgeschützt. Das öffentliche Zertifikat liegt im CA-Volume und unter `/opt/pki/root_ca.crt` auf `docker01`. Gültig 2026-11-03 bis **2126-10-10** (geprüft 2026-11-23). |
| **Intermediate CA** | „Alkitronic Infrastructure CA“, von der Root signiert. Name Constraints (kritisch): erlaubt `internal.alkitronic.com` und `alkitronic.local` inkl. Subdomains, ausgeschlossen alle IPv4/IPv6-Adressen. `maxPathLen 0`. Schlüssel passwortgeschützt im CA-Volume. ECDSA P-256, gültig 2026-11-03 bis **2031-11-02** (geprüft 2026-11-23). |
| **step-ca** | `smallstep/step-ca:0.30.2` auf `docker01`, `/opt/pki/compose.yaml`, Volume `step_ca_data` (extern). Erreichbar unter `https://pki.internal.alkitronic.com:9000`, im Docker-Netz `proxy` unter demselben Namen. |
| **Provisioner `acme`** | ACME für Caddy. Vorlage `acme.tpl`: nur Namen unter `.internal.alkitronic.com`, nur Serverzertifikate (`serverAuth`), 24 h Laufzeit. |
| **Provisioner `it@alkitronic.com`** | JWK, passwortgeschützt. Für manuelle Zertifikate durch Admins. |
| **CA-Policy** | gilt für alle Provisioner: nur `*.internal.alkitronic.com` und `*.alkitronic.local`, genau eine Ebene, keine Wildcard-Zertifikate. |
| **DNS** | Zone `internal.alkitronic.com` im AD-DNS, `pki.internal.alkitronic.com` → `docker01`. |
| **Vertrauen** | GPO „PKI – Alkitronic Root CA“, an die Domäne verknüpft. |
| **Caddy** | einziger ACME-Client, siehe [[Caddy Reverse Proxy]]. |

## Wofür die CA ausstellen darf

Drei Ebenen greifen ineinander:

| Ebene | Wirkung | Schützt auch bei gestohlenem Schlüssel? |
|---|---|---|
| **Name Constraints** im Intermediate | Clients (Windows, Edge, Chrome, Firefox) lehnen Zertifikate für andere Namen ab | **ja** |
| **CA-Policy** in step-ca | step-ca stellt nur `*.internal.alkitronic.com` und `*.alkitronic.local` aus (eine Ebene) | nein |
| **ACME-Vorlage** | über ACME nur `*.internal.alkitronic.com`, nur `serverAuth` | nein |

Dazu kommt das DNS: ACME prüft nur, ob ein Name auf den Anfragenden zeigt. In der Zone `internal.alkitronic.com` können deshalb nur Admins Einträge anlegen. In `alkitronic.local` registrieren sich Rechner selbst, darum ist diese Domain für ACME gesperrt.

| Name | ACME (Caddy) | JWK (Admins) |
|---|---|---|
| `dienst.internal.alkitronic.com` | ✔ | ✔ |
| `server.alkitronic.local` | ✘ | ✔ |
| `a.b.internal.alkitronic.com` | ✘ | ✘ |
| `internal.alkitronic.com` selbst | ✘ | ✘ |
| fremde Domains, IP-Adressen | ✘ | ✘ |

**Benennung:** Dienste immer genau eine Ebene unter `internal.alkitronic.com`.

## DNS

- Zone **`internal.alkitronic.com`**: primär, AD-integriert, auf die DNS-Server der Domäne repliziert, **keine** dynamischen Updates, mit Reverse-Lookup-Zone.
- Zonenrechte: „Authentifizierte Benutzer“ nur **Lesen**. Die Standardrechte „Alle untergeordneten Objekte erstellen“ und „dnsZoneScopeContainer-Objekte erstellen“ sind entfernt. Domänen-Admins, Organisations-Admins und DnsAdmins haben Vollzugriff.
- Die Zone `alkitronic.local` ist unverändert. Dort brauchen die Rechner die Standardrechte für die Selbstregistrierung.
- Einträge: `pki` und die Dienste hinter Caddy (z. B. `pgadmin`), jeweils A-Record auf `docker01`.

## Vertrauen auf Clients

GPO **„PKI – Alkitronic Root CA“**, an die Domäne verknüpft, Sicherheitsfilterung „Authentifizierte Benutzer“:
*Computerkonfiguration → Richtlinien → Windows-Einstellungen → Sicherheitseinstellungen → Richtlinien für öffentliche Schlüssel → Vertrauenswürdige Stammzertifizierungsstellen* → `root_ca.crt`.

- Gilt auf Computerebene: für alle Benutzer, Systemdienste, Browser und RDP.
- Die Root ist **nicht** im NTAuth-Speicher des AD. Zertifikate dieser CA taugen nicht zur Anmeldung an der Domäne. `certutil -dspublish` wird nicht verwendet.
- Firefox übernimmt die Windows-Roots, falls nötig per Firefox-Richtlinie `Certificates → ImportEnterpriseRoots`.
- **Nicht abgedeckt:** Geräte außerhalb der Domäne (MCS, Handys, künftig reine Intune-Geräte), Linux-Server und Container, Java-Truststores. Caddy bekommt die Root direkt eingebunden.

Prüfen auf einem Client, ohne Adminrechte (`gpresult /scope computer` braucht Admin):

```powershell
Get-ChildItem Cert:\LocalMachine\Root | Where-Object Subject -like "*Alkitronic*"
Get-ChildItem HKLM:\SOFTWARE\Policies\Microsoft\SystemCertificates\Root\Certificates   # nur per GPO verteilte Roots
```

Ein Server sendet sein Zertifikat und das Intermediate, nie die Root. Ein Browser ohne Root zeigt deshalb nur zwei Ebenen und warnt.

## Sicherheitsregeln

- Der private Root-Schlüssel bleibt offline und kommt nie auf `docker01`.
- Docker- oder root-Zugriff auf `docker01` ist Zugriff auf die CA.
- Das CA-Volume wird nie ohne verifiziertes Backup gelöscht.
- Schlüssel, Passwortdatei und Passphrasen kommen nie in Git oder in Dokumentation, Ablage in Bitwarden (IT) bzw. offline.
- CA-Backups sind verschlüsselt und zugriffsbeschränkt.
- Kein ungeprüftes Upgrade von step-ca 0.30.2.
- Das öffentliche Root-Zertifikat darf verteilt werden, der private Root-Schlüssel niemals.
- Ein Intermediate wird immer mit Name Constraints ausgestellt, mit neuem Schlüssel. Der alte Schlüssel wird vernichtet.
- Nach Änderungen an `ca.json` die JSON-Syntax vor dem Neustart prüfen.
- Änderungen an Policy, Vorlage und Laufzeiten werden in [[PKI step-ca Betrieb]] dokumentiert.

## Offene Risiken

| Thema | Risiko | Maßnahme | Prio |
|---|---|---|---|
| **Backup** | Das CA-Volume ist nur über das VM-Backup von `docker01` gesichert. Details (Ziel, Verschlüsselung, Zugriff, Offline-Kopie) sind noch zu klären, eine verschlüsselte Offline-Kopie der CA und ein Restore-Test fehlen. Das VM-Backup enthält Schlüssel und Passwortdatei. | Backup-Konzept in [[PKI step-ca Betrieb#Backup]] umsetzen | Hoch |
| **Port 9000 offen** | Port 9000 ist auf allen Interfaces veröffentlicht. Docker umgeht die Host-Firewall, „nur intern“ hängt allein an der LANCOM. Jeder im Netz kann die API erreichen. | Port nur für Admin-PCs freigeben (`DOCKER-USER`-Regeln) oder ganz schließen, Caddy nutzt das Docker-Netz | Hoch |
| **Mehrzweck-Host** | Auf `docker01` laufen weitere Dienste (z. B. Postgres, pgAdmin). Ein kompromittierter Dienst mit Host- oder Docker-Zugriff gefährdet den CA-Schlüssel. Durch die Name Constraints begrenzt auf interne Namen. | Kein Container mit `/var/run/docker.sock`, Docker-/root-Zugang nur für die IT. Mittelfristig eigene VM für step-ca, langfristig Schlüssel in TPM/YubiKey. | Mittel |
| **JWK-Passwort** | Ablage des Provisioner-Passworts ist nicht dokumentiert. | In Bitwarden (IT) ablegen | Mittel |
| **Sperrung** | step-ca hat kein OCSP, CRL ist aus. Ein kompromittiertes Intermediate lässt sich nicht sperren. | Kurze Laufzeiten beibehalten. Notfallablauf siehe [[PKI step-ca Betrieb#Notfall: Intermediate kompromittiert]] | Mittel |
| **Manuelle Laufzeiten** | Standard 24 h, für manuelle Zertifikate (RDP) unpraktisch. Laufzeiten global zu erhöhen schwächt alle Zertifikate. | Bei Bedarf eigener Provisioner mit begrenzter Laufzeit (z. B. max. 90 Tage) | Niedrig |
| **Vertrauen außerhalb der Domäne** | siehe [[#Vertrauen auf Clients]] | Bei der Intune-Umstellung Root per Profil „Vertrauenswürdiges Zertifikat“ verteilen, in Containern ins Truststore einbinden | Mittel (Planung) |
| **Monitoring** | Ablauf von Intermediate oder Root, Ausfall des Containers fallen erst auf, wenn Dienste brechen. | In [[Monitoring]] aufnehmen: Health-Endpunkt, Ablaufdaten, Dienstzertifikate | Mittel |
| **Updates** | Die festgelegte Version muss aktiv gepflegt werden. | Release-Feed von step-ca abonnieren, Image zusätzlich per Digest festlegen | Niedrig |

## RDP

- Die Clients verbinden sich per Kerberos auf `terminal01.alkitronic.local` ([[RDP Single Sign-On Terminal01]]). Kerberos weist die Identität des Servers nach, eine Zertifikatswarnung erscheint dann normalerweise nicht.
- Zertifikate aus der PKI helfen bei Verbindungen per IP, von Geräten außerhalb der Domäne (MCS, künftig reine Entra-Geräte) und für die Signatur von `.rdp`-Dateien ([[RemoteApp SAGE]]).
- Ein RDP-Zertifikat braucht den Namen, mit dem verbunden wird (z. B. `terminal01.alkitronic.local`), *Server Authentication* und den Schlüssel auf dem Server. Ausstellung über den JWK-Provisioner. IP-Adressen sind durch die Name Constraints ausgeschlossen.
- Ohne AD CS gibt es keine automatische Zertifikatsregistrierung in Windows. Möglich wären win-acme gegen den eigenen ACME-Server (nur für `*.internal…`) oder `step` CLI mit geplanter Aufgabe.
- Einschätzung: RDP-Zertifikate erst bei konkretem Bedarf.

## Verhältnis zur Monitoring-Entscheidung

In [[Monitoring#TLS für das Webinterface]] ist Let's Encrypt (DNS-01) unter `int.alkitronic.com` statt einer eigenen CA vorgesehen. Die Begründung dort (NTAuth, ESC-Angriffe) betrifft **AD CS**, nicht step-ca. Für Let's Encrypt spricht weiterhin: Das Zertifikat gilt ohne Root-Verteilung auf jedem Gerät, auch auf Handys und bei MCS.

Vorschlag:
- Dienste, die nur Firmen-PCs nutzen → step-ca über Caddy. Interne Namen landen nicht in öffentlichen CT-Logs.
- Dienste, die auch Handys oder Externe aufrufen (z. B. Zabbix-Alarme) → Let's Encrypt oder Root dort zusätzlich verteilen.
- Eine Subdomain verwenden: `internal.alkitronic.com` statt zusätzlich `int.`.

## Offene Punkte

- [ ] Backup: VM-Backup mit der zuständigen Person klären, verschlüsselte CA-Kopie anlegen, Restore-Test
- [ ] Port 9000 einschränken
- [x] Ablaufdaten von Root und Intermediate ermitteln und hier eintragen (2026-11-23)
- [ ] Erneuerung des Intermediate vor 2031-11-02 einplanen (Erinnerung ca. 3 Monate vorher, zusätzlich im [[Monitoring]])
- [ ] Ablage des JWK-Passworts und der Root-Passphrase dokumentieren (Bitwarden, offline)
- [ ] Verantwortlichkeiten für Root- und Intermediate-Schlüssel festlegen
- [ ] Monitoring für Container, Health-Endpunkt und Ablaufdaten
- [ ] Upgrade- und Rollback-Prozess für step-ca festlegen
- [ ] Notfallablauf „Intermediate kompromittiert“ in den Notfallplan übernehmen ([[Offene Themen Onboarding#5. Notfallplan und Desasterplan]])
- [ ] RDP-Zertifikatsprozess (bei Bedarf)

## Offene Fragen

- Wer hat neben der IT root- bzw. Docker-Rechte auf `docker01`?
- Wer betreibt die PKI dauerhaft (intern oder MCS)?
- Wo liegt der Root-Schlüssel offline (Medium, Anzahl Kopien), wer hat Zugriff?
