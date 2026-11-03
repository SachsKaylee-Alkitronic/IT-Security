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
| Caddy-Integration | offen |
| GPO-Verteilung der Root CA | offen |
| Produktives Backup | noch einzurichten |
| Restore-Test | offen |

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

- [ ] Root-Zertifikat per Gruppenrichtlinie verteilen
- [ ] Verschlüsseltes Backup des Named Volumes einrichten
- [ ] Restore-Verfahren testen und dokumentieren
- [ ] Caddy installieren und mit dem internen ACME-Endpunkt verbinden
- [ ] Erstes Zertifikat für einen internen Docker-Dienst ausstellen
- [ ] Laufzeiten für Serverzertifikate festlegen
- [ ] Renewal-Verhalten testen
- [ ] Zertifikatsrichtlinien für `internal.alkitronic.com` definieren
- [ ] RDP-Zertifikatsprozess definieren
- [ ] Monitoring für Containerstatus und Zertifikatsablauf einrichten (siehe [[Monitoring]])
- [ ] Verantwortlichkeiten für Root- und Intermediate-Schlüssel dokumentieren
- [ ] Upgrade- und Rollback-Prozess für step-ca dokumentieren
- [ ] Bootstrap-Verzeichnis und doppelte Kopien des Intermediate-Keys nach erfolgreichem Backup entfernen
- [ ] IST-Stand in alkiINFRA nachtragen (Docker-Host, Container, DNS-Zone), sobald die Wartung beendet ist
