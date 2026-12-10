---
title: E-Mail-Sicherheit (SPF, DKIM, DMARC) und Fake-Shops
datum: 2026-10-20
aktualisiert: 2026-11-23
autor: Kaylee Sachs (IT)
status: "Idee – erster Schritt: DNS-Einträge prüfen"
tags: [it-security, e-mail, spf, dkim, dmarc, phishing, defender]
---

# E-Mail-Sicherheit (SPF, DKIM, DMARC) und Fake-Shops

Herkunft: Onboarding-Notizen vom 2026-10-01, ausgelagert aus [[Offene Themen Onboarding]].

**IST:** Es werden Scam-Mails im Namen der Firma verschickt. Es gibt Webshop-Scams.

Zwei verschiedene Probleme:

1. **Mails mit unserer echten Absenderdomain (Spoofing):** Dagegen helfen **SPF, DKIM und DMARC**. Das sind DNS-Einträge, keine Lizenzfrage. Ziel ist am Ende DMARC `p=reject`. Erst prüfen, welche Dienste in unserem Namen Mails schicken (M365, HubSpot, Webshop, Newsletter …), sonst landen deren Mails im Spam.
2. **Ähnliche Domains und gefälschte Shops:** Lassen sich technisch nicht verhindern. Möglich sind: auffällige Tippfehler-Domains selbst registrieren, Fake-Shops beim Hoster/Registrar melden, auf der eigenen Website und gegenüber Kunden auf die echte Domain hinweisen.

**Microsoft-Lizenz:** Für **eingehende** Phishing-Mails (z. B. Mails, die sich als Geschäftsführung ausgeben) gibt es *Defender for Office 365 Plan 1* mit Schutz vor Identitätswechsel und Safe Links. Das ist in **Business Premium** enthalten, in Office 365 E3 nicht. Passt zur geplanten Umstellung in [[M365 Lizenzbereinigung]]. Gegen Mails, die Fremde von fremden Servern verschicken, hilft nur DMARC.

**Erster Schritt:** Aktuellen SPF-/DMARC-Eintrag der Domain prüfen (z. B. `nslookup -type=txt _dmarc.alkitronic.com`).
