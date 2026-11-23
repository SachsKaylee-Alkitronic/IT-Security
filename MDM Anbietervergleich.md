---
title: MDM-Anbietervergleich
datum: 2026-11-18
autor: Kaylee Sachs (IT)
status: Entschieden – Intune (Jour Fixe 2026-11-19)
tags: [it-security, mdm, intune]
---

# MDM-Anbietervergleich

> [!summary] Kernaussage
> Für unser Szenario (geteilte Samsung-Tablets mit Entra-Anmeldung, Bedingter Zugriff) ist keine Alternative klar besser als Intune. Intune ist mit Business Premium bezahlt.
> Die Alternativen punkten bei **Windows-Drittanbieter-Patching**, **Linux** und **Hosting in DE**.
> **Vorschlag für die GF:** Intune als Basis, Patching für Windows ggf. ergänzen (Patch My PC, ManageEngine oder NinjaOne).

Anlass: Impuls der GF, auch Nicht-Microsoft-Anbieter zu prüfen (siehe [[#Ausgangslage]]), konkret vor dem MDM-Pilot mit den [[Werkstatt Tablets]].
Plattformen: Windows, Android, iOS wichtig; Linux nice-to-have.
Recherche vom 2026-11-18 (Web, nicht beim Hersteller angefragt). Preise ohne Gewähr.

## Vergleich

| | Win/Android/iOS/Linux | Geteiltes Android-Gerät, Knox/KME | Compliance an Entra-CA | Hosting | Preis (öffentlich) | Windows-Drittanbieter-Patching |
|---|---|---|---|---|---|---|
| **Intune (Business Premium)** | ✓/✓/✓/eingeschränkt | ✓ nativ (Shared Device Mode) | ✓ nativ | MS-Cloud (EU) | in Business Premium enthalten | nur per Add-on (Enterprise App Management) oder Zusatztool |
| **baramundi** (Augsburg) | ✓/✓/✓/✓ | nicht dokumentiert | nicht gelistet, Co-Management mit Intune | On-Prem | auf Anfrage | ✓ Stärke |
| **ManageEngine Endpoint Central** | ✓/✓/✓/✓ | ✓ Shared-Device-App mit Entra-Login | nicht gelistet | Cloud oder On-Prem | Cloud ab ca. 1,32–1,82 $/Endpoint/Monat | ✓ ab „Professional“ |
| **NinjaOne** | ✓/✓/✓/✓ | Kiosk ✓, geteiltes Gerät unbestätigt | nicht gelistet | Cloud | RMM 3,75 $/Gerät/Monat; MDM nicht öffentlich | ✓ Stärke |
| **Hexnode** | ✓/✓/✓/(✓) | Kiosk ✓ | unbestätigt (nur Forenaussage) | Cloud | 2,20–4,70 $/Gerät/Monat | nur Tarif „Ultra“ |
| **Samsung Knox Manage** | ✓/✓/✓/– | ✓ tiefste Knox-Integration | ✓ offizieller MS-Partner | Cloud | nicht öffentlich | – |
| **Relution** (Stuttgart) | ✓/✓/✓/? | Kiosk ✓, KME ✓, geteilt nur iOS/Windows | nicht gelistet | DE-Cloud oder On-Prem | nicht öffentlich | nicht erkennbar |

Aussortiert: Jamf (nur Apple), Ivanti und Omnissa Workspace ONE (zu groß für ~50 MA), Scalefusion (rein mobil), Matrix42 (wirkt überdimensioniert, CA-Compliance unbestätigt).

## Wichtige Einschränkung

Microsofts Partnermodell für Compliance an den Bedingten Zugriff unterstützt **nur Android, iOS, macOS – kein Windows**, und nur einen Partner pro Plattform. Mit einem Fremd-MDM gibt es unter Windows keine Compliance-Durchsetzung über CA.

## Intune: Vor- und Nachteile

**Dafür:** ohne Zusatzkosten mit Business Premium, geteilte Geräte nativ, CA auf allen Plattformen, Defender for Business integriert, Dienstleister (MCS) kennen es.

**Dagegen:** Linux nur eingeschränkt (Ubuntu/RHEL, v. a. Compliance); Windows-Drittanbieter-Patching nicht in Business Premium (aktuell prüfen); komplexe Oberfläche, hoher Einarbeitungsaufwand für eine Person; kein Hosting in DE/On-Prem.

Hinweis: Android/iOS-Geräte lassen sich unabhängig vom AD direkt in Intune aufnehmen. Die Abhängigkeit AD → Entra-Sync betrifft nur Windows.

## Offen / unbestätigt

- [ ] Hexnode: Compliance an CA wirklich möglich?
- [ ] NinjaOne: MDM-Preis, geteilte Geräte
- [ ] baramundi: Kiosk/KME für Android
- [ ] EU-Hosting bei ManageEngine, Hexnode, NinjaOne
- [ ] Enterprise App Management: aktueller Lizenzstand für Business Premium

## Ausgangslage

Aus den Onboarding-Notizen ([[Offene Themen Onboarding]], Nr. 9):

**Stand:** Intune ist das langfristige Ziel (nach AD/Entra-Sync und Business Premium). Intune ist in Business Premium bereits enthalten.

**Impuls der GF:** Auch andere Anbieter als Microsoft prüfen.

**Für den Vergleich:**
- Andere Anbieter kosten zusätzlich, Intune ist mit Business Premium schon bezahlt.
- Kandidaten z. B. baramundi (deutscher Anbieter), Matrix42, NinjaOne, ManageEngine Endpoint Central.
- Kriterien: Windows und Handys, Softwareverteilung und Updates, Zusammenspiel mit Entra (Bedingter Zugriff), Hosting/Datenstandort, Aufwand für eine Person plus MCS, Erfahrung von MCS mit dem Produkt.

## Quellen

- https://learn.microsoft.com/en-us/intune/intune-service/protect/device-compliance-partners
- https://docs.samsungknox.com/admin/knox-manage/faq-for-smb/
- https://docs.samsungknox.com/admin/knox-manage/new-console/connect-with-identity-providers/configure-knox-manage-as-a-compliance-partner-for-microsoft-intune/
- https://www.manageengine.com/mobile-device-management/help/asset_management/android_shared_device.html
- https://www.manageengine.com/eu/products/desktop-central/pricing.html
- https://www.baramundi.com/en/pressrelease/baramundi-management-suite-2025-r2-expands-control-of-mobile-and-linux-devices-and-accelerates-vulnerability-scanning/
- https://baramundi.com/en/management-suite/module/mobile-devices-premium
- https://www.ninjaone.com/docs/mdm/android-device-enrollment-and-policies/android-application-management/android-kiosk-mode/
- https://www.hexnode.com/blogs/hexnode-uem-pricing-breakdown/
- https://www.hexnode.com/forums/topic/microsoft-365-conditional-access-sees-hexnode-managed-kiosk-tablets-as-byod/
- https://relution.io/en/relution-features/
- https://hub.relution.io/en/docs/android-enterprise/enrollment/kme/
- https://techcommunity.microsoft.com/blog/microsoftintuneblog/introducing-microsoft-intune-enterprise-app-management/3981044
