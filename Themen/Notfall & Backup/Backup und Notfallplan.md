---
title: Backup, Notfallplan und Desasterplan
datum: 2026-10-20
aktualisiert: 2026-11-23
autor: Kaylee Sachs (IT)
status: In Klärung mit MCS
tags: [it-security, backup, notfallplan, desasterplan, ransomware]
---

# Backup, Notfallplan und Desasterplan

Herkunft: Onboarding-Notizen vom 2026-10-01, ausgelagert aus [[Offene Themen Onboarding]]. Siehe auch [[USV Stromversorgung]].

**IST:** Es gibt einen Notfallplan. Er ist sehr allgemein, ob er befolgt wird, ist fraglich.

**SOLL:**
- **Grundsatz:** Kein Lösegeld bei Ransomware. Schriftlich festhalten und von der Geschäftsführung bestätigen lassen.
- **Aushang (physisch):** Eine Seite für alle Mitarbeitenden: Was tun bei Verdacht (Gerät vom Netz, nicht ausschalten, wen anrufen). Vorlage: IT-Notfallkarte des BSI.
- **Notfallplan für IT/GF:** Wer entscheidet, wer wird informiert (MCS, Versicherung, Datenschutz, ggf. Polizei), Telefonnummern auf Papier, weil Teams und Mail dann ggf. nicht gehen.
- **Desasterplan „alles weg“:** Was brauchen wir in welcher Reihenfolge wieder (SAGE, Mail, DATEV …)? Wie lange dauert das? Ist das mit den Backups überhaupt möglich?
- **Backups:** Grundlage für alles. Mindestens eine Kopie offline oder unveränderbar, damit Ransomware sie nicht mitverschlüsselt. Wiederherstellung regelmäßig testen.
- Notfallzugänge offline (siehe [[Passwort Manager]], KeePassXC im Tresor).

**Jour Fixe 2026-11-26:** Unverschlüsseltes Backup und nicht unveränderbare Cloud-Kopie angesprochen. Entscheidung über die Beauftragung bei MCS wartet auf Alex. → [[Jour Fixe 2026-11-26 Protokoll]]

**Antwort MCS (Mail, 2026-11-19), siehe alkiINFRA `hyper-v/Backup`:**
1. Active Backup for Business auf der Backup-NAS sichert die VMs direkt über den Hyper-V-Host.
2. Hyper Backup kopiert die Sicherung danach verschlüsselt in die Synology C2 Cloud.
3. Zusätzlich wird das Backup der Vollnhals-NAS über VPN auf unsere NAS gesichert.

Damit gibt es eine Kopie außer Haus (C2). **Antworten MCS im Termin 2026-11-19** (alkiINFRA `hyper-v/Backup`):
- [x] Backup-NAS ist `nas01` (192.168.0.66). Hyper-V pusht zur NAS.
- [x] C2-Kopie ist **nicht** schreibgeschützt. Die NAS hat in C2 keine Löschrechte, Zugangsdaten zu C2 hat nur MCS (gutes Kennwort + 2FA).
- [x] NAS-Zugangsdaten liegen in Bitwarden. **Das Backup ist unverschlüsselt** (widerspricht der Mail: „verschlüsselt in die C2 Cloud“).
- [x] Fehlgeschlagene Backups werden an MCS gemeldet.
- [x] Vollständige Desaster-Wiederherstellung wurde getestet. Neuer Test sinnvoll → 2027 Q2/Q3.
- [x] M365 wird gesichert, inkl. Sicherung pro Postfach, ca. 2 TB.
- [ ] Wie oft wird gesichert, wie lange aufbewahrt? → Hans fragen. → 2026-11-23 per Mail an Hans (MCS) gefragt, Antwort ausstehend.
- [ ] Was ist die Vollnhals-NAS, und wer ist dafür zuständig?
- [ ] Wie und wohin wird M365 gesichert?

**Einordnung / Folgepunkte:**
- [ ] **Verschlüsselung klären:** Mail und Termin widersprechen sich. Ist die C2-Kopie unverschlüsselt, liegen alle Firmendaten (inkl. Personal- und Finanzdaten) im Klartext beim Cloudanbieter. Hyper-Backup-Verschlüsselung (clientseitig) aktivieren, Schlüssel in den Notfalltresor.
- [ ] **Löschschutz:** Das Risiko liegt jetzt beim C2-Konto von MCS. Ein gekapertes MCS-Konto könnte die Cloud-Kopie löschen. Prüfen, ob C2 Storage unveränderbare Sicherungen (Immutable Backup) für unseren Tarif anbietet.

**Prüfen:** Gibt es eine Cyber-Versicherung? Die hat oft eigene Vorgaben und eine Notfall-Hotline.
