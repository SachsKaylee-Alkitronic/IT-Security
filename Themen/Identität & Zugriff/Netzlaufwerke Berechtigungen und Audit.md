---
title: "Netzlaufwerke: Berechtigungen und Audit"
datum: 2026-10-20
aktualisiert: 2026-11-23
autor: Kaylee Sachs (IT)
status: Idee – Bestandsaufnahme offen
tags: [it-security, netzlaufwerke, berechtigungen, audit, ransomware]
---

# Netzlaufwerke: Berechtigungen und Audit

Herkunft: Onboarding-Notizen vom 2026-10-01, ausgelagert aus [[Offene Themen Onboarding]].

## Berechtigungen

**IST:** Vermutlich hat jeder Zugriff auf alle Laufwerke, zumindest auf alles innerhalb eines Laufwerks. Privatgeräte werden teilweise angeschlossen (siehe [[WLAN und Privatgeräte]]). Ein einzelnes infiziertes Gerät kann so per Ransomware alle Freigaben verschlüsseln.

**Idee:**
- Erst aufnehmen: Welche Freigaben gibt es, auf welchem Server, wer hat welche Rechte?
- Berechtigungskonzept nach Abteilung: AD-Gruppe pro Abteilung und Zugriffsstufe (Lesen / Ändern), Rechte nur an Gruppen, nie an einzelne Personen.
- Transparenz erhalten: Ein gemeinsames Laufwerk für alle bleibt möglich, aber sensible Bereiche (Personal, Rechnungswesen, Geschäftsführung) werden getrennt.
- Ändern mit MCS planen und vorher ankündigen, sonst fehlen am nächsten Morgen Zugriffe.

## Zugriffe auditieren

**Ziel:** Nachvollziehen können, wer wann auf welche Daten zugegriffen oder sie gelöscht hat, und Anmeldungen von Admin-Konten sehen.

**Idee:**
- Windows-Überwachung (Dateisystem-Audit, Anmeldeereignisse) gezielt für sensible Freigaben aktivieren.
- Die Ereignisse zentral sammeln, z. B. über das [[Monitoring]] oder Defender.
- M365: Prüfen, ob das Microsoft-Purview-Überwachungsprotokoll aktiv ist.
- Sinnvoll erst nach der Bereinigung der Berechtigungen (oben), sonst sind die Protokolle voll von Zugriffen, die eigentlich gar nicht erlaubt sein sollten.
