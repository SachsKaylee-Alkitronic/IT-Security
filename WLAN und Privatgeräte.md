---
title: WLAN und Privatgeräte
datum: 2026-10-20
aktualisiert: 2026-11-23
autor: Kaylee Sachs (IT)
status: Idee – Bestandsaufnahme Crew-WLAN offen
tags: [it-security, wlan, netzwerk, privatgeraete, werkstatt]
---

# WLAN und Privatgeräte

Herkunft: Onboarding-Notizen vom 2026-10-01, ausgelagert aus [[Offene Themen Onboarding]]. Siehe auch [[Werkstatt Tablets]] (Firmengerät für QA-Fotos).

**IST:**
- Drei WLANs: `alkitronic` (Firma), `alkitronic-crew` (für Privatgeräte gedacht, hat aber Zugriff auf die Netzlaufwerke), `alkitronic-gast` (Gäste).
- Im Crew-WLAN vergibt offenbar nicht der DC die Adressen (siehe alkiINFRA `dc` → DHCP).
- Privatgeräte im Netz, z. B. Boomboxen mit chinesischer Firmware.
- In der Werkstatt werden private Handys und PCs angeschlossen, weil so die QA-Fotos erstellt werden.

**SOLL:**
- `alkitronic-crew` abschaffen. Privatgeräte, wenn überhaupt, ins Gast-WLAN: nur Internet, Geräte untereinander isoliert.
- `alkitronic` nur für Firmengeräte. Später Anmeldung per Zertifikat statt gemeinsamem WLAN-Passwort (braucht Intune bzw. AD CS).
- Firmenhandys müssen nicht ins Firmen-WLAN, Gast oder ein eigenes Netz reicht.
- **QA-Fotos:** Firmengerät für die Werkstatt (z. B. ein Tablet oder Handy) mit Upload direkt nach SharePoint/OneDrive. Erst danach Privatgeräte verbieten, sonst steht der Prozess.
- Vorher mit MCS klären: Was hängt alles im Crew-WLAN? Wer wäre betroffen?
  - Antwort MCS (2026-11-19): Wild gemischt. Das Crew-WLAN ist eigentlich für Privatgeräte der MA gedacht, daran hält sich aber niemand. Wird irgendwann abgeschafft. → Geräte selbst erfassen (z. B. über die DHCP-Leases im Crew-WLAN).
