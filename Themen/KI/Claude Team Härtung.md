---
title: Claude Team Härtung
datum: 2026-10-19
autor: Kaylee Sachs (IT)
status: "In Umsetzung – Sofortmaßnahmen erledigt, Maßnahmen 2–4 offen"
tags: [it-security, claude, ki, datenschutz, gpo]
---

# Claude (Team-Plan) absichern

> [!summary] Kernaussage
> Firmendaten in Claude sollen nur im **Team-Konto** von alkitronic landen und nicht als Feedback bei Anthropic.
> Dafür sind drei Maßnahmen nötig:
> 1. **Feedback zentral abschalten**: eine Einstellung im Admin-Bereich.
> 2. **Private Claude-Konten mit Firmenadresse auflösen**: Mitarbeitende migrieren sie ins Team-Konto.
> 3. **Desktop-App per Gruppenrichtlinie auf die Firmenorganisation festlegen** (`forceLoginOrgUUID`). Falls Claude Code im Einsatz ist, dort zusätzlich Feedback und Telemetrie abschalten.
> Kostet nichts. Der Aufwand liegt überwiegend in der Kommunikation mit den Mitarbeitenden.

## Ausgangslage

- alkitronic nutzt Claude im **Team-Plan** (laut alkiINFRA: Firmenlizenzen ohne Datenweitergabe, genutzt von IT und Rechnungswesen).
- Einige Mitarbeitende sehen in der App eine Auswahl „Persönlich“ / „Team“, andere nicht. **Ursache:** Diese Mitarbeitenden hatten vorher schon ein **privates Claude-Konto mit derselben Firmen-E-Mail**. Beim Team-Beitritt haben sie „Keep both accounts“ gewählt, deshalb laufen beide Konten parallel.
- Das private Konto gehört dem Mitarbeitenden, nicht alkitronic. Für dieses Konto gelten die Verbraucherbedingungen. Training mit den Daten steuert der Nutzer selbst, es gibt keinen DPA und keine Kontrolle durch die Admins.

### Was der Team-Plan zusagt

| Thema | Zusage |
|---|---|
| Modelltraining | **Kein Training** mit Chats, Prompts und Dateien (Commercial Terms) |
| DSGVO | DPA inkl. EU-Standardvertragsklauseln **automatisch** Teil der Commercial Terms, keine separate Unterschrift |
| Chats | Bleiben gespeichert, bis Nutzer oder Admin sie löschen. Gelöschte Chats werden im Backend innerhalb von 30 Tagen entfernt |
| **Feedback** (Daumen hoch/runter) | Der **ganze Chat** wird mitgeschickt und **5 Jahre** gespeichert |
| Von den Sicherheitssystemen markierte Chats | Inhalte bis zu 2 Jahre, Klassifizierungswerte bis zu 7 Jahre |
| Eigene Löschfristen, Zero Data Retention | **Nur Enterprise**, nicht im Team-Plan |

**Größte Lücke im Team-Plan:** das Feedback. Ein Klick auf den Daumen gibt vertrauliche Chats für 5 Jahre an Anthropic weiter.

## Maßnahmen

### 1. Feedback zentral abschalten (Admin-Bereich)

- [x] claude.ai → **Organization settings → Data and Privacy → „Rate chats“** deaktivieren ✅ 2026-11-24
- Nur **Owner / Primary Owner** können das ändern
- [x] Danach mit einem Testkonto in **Web, Desktop und Mobile** prüfen, ob die Daumen-Buttons verschwunden sind. Die Doku sagt nicht ausdrücklich, ob die Einstellung überall gilt.

### 2. Private Konten auflösen (Mitarbeitende)

Betroffen sind alle, bei denen unten links in der App zwischen zwei Konten gewechselt werden kann.

Ablauf für jeden betroffenen Mitarbeitenden:
1. In der App ins **Team-Konto** wechseln. Nur dort gibt es „Close your personal account“.
2. Wählen:
   - **Bring your data with you**: Chats, Projekte, Dateien und Memory wandern ins Team-Konto, das private Konto wird geschlossen. **Empfohlen**, wenn dort schon Firmendaten liegen.
   - **Delete your data**: Das private Konto wird ohne Übernahme geschlossen. Vorher kann man die Daten exportieren.
3. Ein privat bezahltes Pro- oder Max-Abo wird gekündigt. **Ausnahme:** Ein Abo über den Apple App Store muss man selbst in der Apple-ID kündigen.

Hinweise für die Mitarbeitenden:
- Eigene Skills, Connectoren, veröffentlichte Artifacts und Share-Links werden **nicht** übertragen
- Die Migration lässt sich **nicht rückgängig** machen
- Wer Claude privat weiter nutzen möchte, nutzt dafür eine **private E-Mail-Adresse**, nicht die Firmenadresse

Im Team-Plan lässt sich das **nicht zentral erzwingen**. Nur im Enterprise-Plan können Admins Konten auf der Domain übernehmen. Deshalb: per Mail anweisen und in die IT-Richtlinie aufnehmen.

### 3. Claude Desktop per Gruppenrichtlinie festlegen

Alle Client-PCs sind in der Domäne `alkitronic.local`, die Verteilung läuft also per **GPO (Registry-Einstellungen)** auf die OU der Client-PCs.

**Pfad:** `HKLM\SOFTWARE\Policies\Claude`

| Wert | Typ | Inhalt | Wirkung |
|---|---|---|---|
| `forceLoginOrgUUID` | REG_SZ | `<Org-UUID von alkitronic>` | In der Desktop-App ist nur die Anmeldung an der Firmenorganisation möglich, private Konten werden abgewiesen |

- Einen eigenen Schlüssel für Feedback gibt es in der Desktop-App **nicht**. Das regelt Maßnahme 1.
- **Wichtig:** `forceLoginOrgUUID` wirkt **nur in der Desktop-App** auf verwalteten Clients. Browser (claude.ai) und Handy bleiben offen. Deshalb ist Maßnahme 2 trotzdem nötig.
- Die App liest die Einstellung beim Start, also nach dem Ausrollen beenden und neu öffnen.
- [x] Org-UUID ermitteln (steht nicht in der Doku, im Admin-Bereich bzw. beim Anthropic-Support) ✅ 2026-11-24
→ `35b13bc6-460c-4de7-a91e-040bbba4df52`, siehe [[#Organisations-IDs]]

- [ ] Weitere Schlüssel prüfen (optional, siehe Quellen): `secureVmFeaturesEnabled` (Cowork), `allowedWorkspaceFolders`, `isLocalDevMcpEnabled`, `isDesktopExtensionEnabled`. Erst entscheiden, wenn klar ist, wer was nutzt.

### 4. Claude Code (nur falls im Einsatz)

Per GPO als JSON in `HKLM\SOFTWARE\Policies\ClaudeCode`, Wert `Settings` (REG_SZ):

```json
{
  "env": {
    "DISABLE_FEEDBACK_COMMAND": "1",
    "CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY": "1",
    "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": "1"
  }
}
```

- Sperrt `/feedback`, `/bug` und `/share`, die Umfragen mit Sitzungs-Upload sowie Telemetrie und Fehlerberichte
- Alternative ohne GPO: `C:\Program Files\ClaudeCode\managed-settings.json` (gleicher Inhalt)
- Cloud-Sitzungen lesen die Richtlinie vom Gerät nicht. Dafür gibt es die „Server-managed settings“ im Admin-Bereich.
- **Achtung:** Ist der JSON-Wert fehlerhaft, startet Claude Code nicht. Vorher an einem Client testen.

## Stand 24.11.2026

Aus dem [[Christoph Schmid Termin 2026-11-24 Protokoll|Termin mit Christoph]]:
- [x] Claude-Organisation an Kaylee übergeben ✅ 2026-11-24
- [x] Rollen festlegen: Christoph wieder Primary Owner (wegen der Rechnungen), übrige Rollen klären ✅ 2026-11-30
→ Primary Owner an Christoph übertragen, Kaylee Owner, alle übrigen User
- 7 Personen haben Zugriff. Claude Code und Cowork werden genutzt und bleiben erlaubt (Maßnahme 4 ist damit relevant).
- Copilot deckt die Integrationswünsche nicht ab. Neubewertung Copilot vs. Claude Ende Q1/2027.
- Offene Punkte werden am 30.11.2026, 14:30 besprochen: [[Christoph Schmid Termin 2026-11-30 Briefing]]

Umgesetzt:
- [x] „Rate chats“ und Location Metadata abgeschaltet ✅ 2026-11-24
- [x] „Ask alki Technik“ (Enterprise Search) deaktiviert ✅ 2026-11-24
- [x] Org-UUID ermittelt ✅ 2026-11-24
- [x] Mitgliederliste geprüft ✅ 2026-11-24

### Organisations-IDs

| ID | Wert | Verwendung |
|---|---|---|
| Organization ID | `35b13bc6-460c-4de7-a91e-040bbba4df52` | Wert für `forceLoginOrgUUID` (Maßnahme 3) |
| Parent organization ID | `7530c4e7-3472-4a41-b8d3-e15ab8c47a32` | Übergeordneter Container für SSO, verifizierte Domains und Gruppen. Bei Team-Plänen wird er angelegt, sobald SSO zum ersten Mal eingerichtet wird. Für die GPO nicht relevant |

Da die Domain verifiziert ist, existiert die Parent-Organisation.

- [x] Domain `alkitronic.com` verifiziert ✅ 2026-11-24
- [x] SSO über Entra ID eingerichtet ✅ 2026-11-24

- [ ] SSO: Anmeldung mit einem normalen Nutzerkonto testen; klären, ob die Anmeldung per SSO erzwungen ist und wie Nutzer bereitgestellt werden (Zuweisung in Entra, JIT/SCIM)
→ 30.11.: SSO wird erzwungen, aber nicht jeder soll dadurch automatisch eine Lizenz bekommen. Umsetzung siehe [[#Stand 30.11.2026]]

### Connectoren (Stand 24.11.)

Liste: alkiINFRA `claude/Connectoren`. 21 von 22 Connectoren sind für alle freigegeben, GitHub nicht. Ein M365-Connector ist nicht eingetragen.

Vorschlag nach dem Grundsatz „nur, was wir nutzen“:

| Behalten | Begründung |
|---|---|
| Asana | Im Einsatz |
| HubSpot | CRM-Migration läuft |
| Microsoft Learn | Nur öffentliche Doku, keine Firmendaten |
| Claude Data, Meetings | Funktionen von Anthropic selbst |
| TradingView MCP | Wird vom Controlling genutzt (30.11.) |
| Microsoft 365 (neu) | Freigegeben am 30.11., nur lesend |

| Deaktivieren (Vorschlag) | Begründung |
|---|---|
| Gmail, Google Calendar/Docs/Drive/Sheets/Slides | alkitronic nutzt M365. Die Connectoren ermöglichen, private Google-Konten anzubinden und Firmendaten dorthin zu schreiben |
| Box, Notion, Slack, Linear, monday.com, Intercom | Nicht im Einsatz (prüfen) |
| Figma, Canva | Nur behalten, wenn Marketing sie nutzt |
| Atlassian (Custom) | Klären, wer ihn eingetragen hat und ob Jira/Confluence genutzt wird |

- [ ] Claude: Nicht genutzte Connectoren gemäß Vorschlag deaktivieren (am 30.11. freigegeben; TradingView MCP bleibt)
→ Kaylee
- [x] Claude: Herkunft des Custom-Connectors Atlassian klären ✅ 2026-11-30
→ Unbekannt. alkitronic nutzt kein Atlassian → entfernen
- [x] Claude: Custom-Connector Atlassian entfernen ✅ 2026-11-30
→ Entfernt. Konfiguration zum Wiederherstellen (URL `https://mcp.atlassian.com/v1/mcp/authv2`, Browser sign-in) in alkiINFRA `claude/Connectoren`

## Stand 30.11.2026

Aus dem [[Christoph Schmid Termin 2026-11-30 Protokoll|Termin mit Christoph 30.11.]]:
- **Rollen:** Christoph ist Primary Owner (Rechnungen), Kaylee Owner, alle übrigen User. Nur Owner und Primary Owner sehen die Nutzungsauswertung.
- **Lizenzen:** Werden beantragt. Eine Person bekommt ein KI-Tool (Copilot oder Claude). Regeln in der [[KI-Richtlinie]].
- **Nutzungsprüfung:** Christoph und Kaylee alle 2 Monate (Analytics im Admin-Bereich: Ranglisten pro Person nach Chats und Projekten, Claude Code pro Person; Cowork nur gesamt). Christoph organisiert den Regeltermin. Es gibt keinen Betriebsrat.
- **SSO:** wird erzwungen. Nicht jeder soll dadurch automatisch einen bezahlten Platz bekommen.
- **Abrechnung nach Verbrauch:** Im Team-Plan braucht jedes Mitglied einen Platz; usage credits greifen erst nach dem Kontingent des Platzes (Obergrenzen je Mitglied möglich). Reine Verbrauchsabrechnung nur im usage-based Enterprise-Plan. Details: [[Christoph Schmid Termin 2026-11-30 Protokoll#Abrechnung nach Verbrauch im Team-Plan]]
- **Microsoft-365-Connector:** für alle freigegeben, nur lesend; Schreibrechte, falls möglich, nur nach Genehmigung. Die Mitarbeitenden nutzen Claude bereits über die Add-Ins in M365. Details zum Connector: [[Christoph Schmid Termin 2026-11-30 Briefing#Microsoft-365-Connector (Mail, Kalender, Teams, SharePoint)]]
- **„Ask alki Technik“** bleibt deaktiviert, siehe [[Claude Wissensdatenbank]].
- **Gewünschte Integrationen:** Microsoft 365, HubSpot, Asana, TradingView MCP, alkiINFRA, Microsoft Learn.

- [ ] SSO erzwingen; Bereitstellung so einrichten, dass nicht jeder automatisch einen Platz bekommt (Zuweisung der Enterprise-App in Entra, Verhalten bei JIT prüfen)
→ Kaylee
- [x] Microsoft-365-Connector: der Organisation hinzufügen, Entra-Zustimmung erteilen, nur Lesezugriff ✅ 2026-11-30
→ Eingerichtet, siehe [[#Microsoft-365-Connector (eingerichtet 30.11.2026)]]
- [x] Microsoft-365-Connector: prüfen, ob Schreibrechte pro Nutzer oder Gruppe nach Genehmigung freigegeben werden können (der Admin-Consent-Link genehmigt sonst alle Berechtigungen) ✅ 2026-11-30
→ Im Team-Plan nicht möglich (nur Enterprise über eigene Rollen). Schreibwerkzeuge lassen sich nur organisationsweit je Werkzeug auf Always allow / Needs approval / Blocked stellen
- [ ] Regeltermin Lizenzprüfung alle 2 Monate einrichten (Kalender)
→ Christoph

## Microsoft-365-Connector (eingerichtet 30.11.2026)

Umsetzung der Entscheidung aus dem [[Christoph Schmid Termin 2026-11-30 Protokoll|Termin mit Christoph]]: für alle Claude-Nutzer, lesend. IST-Konfiguration mit App-IDs: alkiINFRA `claude/Connectoren`.

**Aufbau:** Zwei Enterprise-Apps in Entra. Der *Client* ist die Anmeldung und holt ein Token für den *Server*; der *Server* hält die delegierten Graph-Berechtigungen (On-Behalf-Of). Claude sieht nur, was der angemeldete Nutzer ohnehin sehen darf.

**Wie eingerichtet** (Option 2 „Manual setup in Microsoft Entra ID“ aus der [Anthropic-Doku](https://support.claude.com/en/articles/12542951-set-up-the-microsoft-365-connector)):
1. Sicherheitsgruppe **„Claude Zugriff“** mit allen Claude-Nutzern angelegt.
2. Beide Service Principals per Graph Explorer angelegt (`POST /servicePrincipals` mit der App-ID). Der Graph Explorer brauchte dafür die Zustimmung zu `Application.ReadWrite.All`.
3. Admin-Zustimmung über die `adminconsent`-URL je App, mit dem Admin-Konto.
4. Bei beiden Apps „Zuweisung erforderlich“ = Ja, nur die Gruppe zugewiesen (das automatisch eingetragene Admin-Konto wieder entfernt).
5. In Claude: Connector hinzugefügt, mit dem normalen Konto verbunden, Default Permissions „Ask“, alle Schreibwerkzeuge „Block“, Ausnahme E-Mail-Entwürfe anlegen und löschen.

**Wichtig:**
- In Entra hat der Server weiterhin alle Schreibrechte (`Mail.Send` usw.). **Gesperrt wird nur über die Werkzeug-Einstellungen in Claude.** Blockierte Werkzeuge werden Claude gar nicht angeboten (geprüft 30.11.).
- Wer Claude bekommt, muss in die Gruppe „Claude Zugriff“, sonst kann er den Connector nicht verbinden.
- Stufe 2 (Schreiben) später nur für alle gleichzeitig und am besten mit „Needs approval“; Freigabe pro Person nur im Enterprise-Plan.

- [ ] Zustimmung `Application.ReadWrite.All` für den Graph Explorer wieder entziehen (Entra → Unternehmensanwendungen → Graph Explorer → Berechtigungen)
→ Kaylee
- [ ] SSO-App „Anthropic“: Gruppe „Claude Zugriff“ zuweisen (bisher ist nur Kaylee zugewiesen, „Zuweisung erforderlich“ ist aktiv) – Voraussetzung für die SSO-Erzwingung
→ Kaylee
- [ ] Nutzer informieren: Microsoft 365 kann unter Customize → Connectors verbunden werden (lesend, Entwürfe möglich)
→ Kaylee
- [ ] Prüfen, ob es ein Werkzeug für neue E-Mail-Entwürfe gibt (bisher nur Antwort-Entwürfe sichtbar)
→ Kaylee

## Rollout

- [x] Klären, wer Owner der Claude-Organisation ist (alkiINFRA nennt Christoph Schmid als Ansprechpartner) ✅ 2026-11-24
→ Christoph hat die Organisation an Kaylee übergeben
- [x] **Maßnahme 1:** „Rate chats“ abgeschaltet, zusätzlich Location Metadata ✅ 2026-11-24
- [x] „Rate chats“: Daumen-Buttons sind weg (in Claude geprüft) ✅ 2026-11-24
- [ ] Betroffene Mitarbeitende mit privatem Zweitkonto ermitteln (Umfrage oder Rundmail: „Siehst du unten links zwei Konten?“)
→ 30.11.: Christoph selbst ist betroffen, zieht um, sein privates Abo ist gekündigt
- [ ] Christophs privates Claude-Konto sperren 📅 2026-12-07
→ Kaylee. Hinweis: Im Team-Plan können Admins private Konten nicht zentral schließen; Christoph schließt es selbst über „Close your personal account“ im Team-Konto, die GPO (Maßnahme 3) sperrt es zusätzlich in der Desktop-App
- [ ] **Maßnahme 2:** Rundmail mit Anleitung zur Migration, Frist ca. 2 Wochen
- [x] Org-UUID ermitteln: `35b13bc6-460c-4de7-a91e-040bbba4df52` ✅ 2026-11-24
- [ ] **Maßnahme 3:** GPO an einem Test-Client ausrollen, Anmeldung mit privatem und Team-Konto testen
- [ ] GPO auf alle Client-PCs ausrollen (ggf. durch MCS)
- [ ] **Maßnahme 4:** Claude Code wird genutzt (24.11.): `Settings`-Wert testen und ausrollen
- [ ] KI-Nutzungsregel in die IT-Richtlinie aufnehmen: Firmendaten nur im Team-Konto, kein Firmenkonto für private Nutzung
→ Am 30.11. beschlossen, wird Teil der [[KI-Richtlinie]]
- [ ] alkiINFRA-Note `apps/claude` nach Umsetzung aktualisieren (IST-Stand)
→ Einstellungen, Org-IDs, SSO und Connectoren am 24./25.11. eingetragen; Maßnahmen 2–4 folgen

## Offene Fragen

- [x] Wie viele Lizenzen sind aktuell vergeben, und wer nutzt Claude? (alkiINFRA nannte IT und Rechnungswesen) ✅ 2026-11-24
→ 7 Personen mit Zugriff: Alekss, Daniel, Tobi, Phil, Zeljko, Christoph, Kaylee
- [x] Wird Claude Code oder Cowork genutzt? Sollen sie erlaubt bleiben? ✅ 2026-11-24
→ Beides genutzt und erlaubt
- [x] Wie wird die Org-UUID am einfachsten ermittelt? ✅ 2026-11-24
→ Im Admin-Bereich, siehe [[#Organisations-IDs]]
- [x] Lohnt Enterprise später?
→ Bewertung siehe unten: **derzeit nein**. Neu bewerten ab ca. 20 Nutzern oder wenn Audit-Logs/Löschfristen verpflichtend werden
- [x] Datenschutzbeauftragten einbinden: DPA und Unterauftragsverarbeiter prüfen, Eintrag im Verzeichnis der Verarbeitungstätigkeiten ✅ 2026-11-30
→ Übertragen in die [[KI-Richtlinie#Entscheidungen 30.11.2026|KI-Richtlinie]] (Kaylee spricht Kreiti an)

## Bewertung Enterprise-Plan (Stand 10/2026)

**Preise:** Enterprise kostet 20 $ pro Platz und Monat bei jährlicher Abrechnung, **mindestens 20 Plätze**. Die Nutzung wird **zusätzlich nach API-Preisen** abgerechnet. Team kostet 20–25 $ (Standard) bzw. 100–125 $ (Premium) pro Platz und Monat, 2 bis 150 Plätze, Nutzung inklusive.

| Funktion | Team | Enterprise | Nutzen für alkitronic |
|---|---|---|---|
| SSO (Entra ID) + Domain-Verifizierung | ✓ | ✓ | Geht schon mit Team, **umsetzen** |
| Verwaltung der Desktop-App per Richtlinie | ✓ | ✓ | Geht schon mit Team (siehe Maßnahme 3) |
| **Domain Capture** / private Konten übernehmen | – | ✓ | Würde Maßnahme 2 erzwingen statt anordnen |
| **SCIM** (Benutzer automatisch aus Entra) | – | ✓ | Automatisches Deaktivieren beim Austritt. Bei wenigen Nutzern auch manuell machbar |
| **Audit-Logs**, Compliance-API | – | ✓ | Nachvollziehbarkeit, wer was getan hat |
| **Eigene Löschfristen** | – | ✓ | z. B. Chats nach 90 Tagen automatisch löschen |
| Rollen und feine Berechtigungen | – | ✓ | Bei wenigen Nutzern kaum relevant |
| IP-Allowlisting / Netzwerkzugriff | – | ✓ | Zugriff nur aus dem Firmennetz |

**Fazit:** Bei wenigen Nutzern (IT, Rechnungswesen) sprechen die Mindestabnahme von 20 Plätzen und die schwer planbaren Nutzungskosten dagegen. Die Lücken des Team-Plans lassen sich organisatorisch schließen: SSO über Entra ID, Maßnahmen 1–3 und Offboarding über die Checkliste. **Neu bewerten**, wenn ca. 20 oder mehr Mitarbeitende Claude nutzen oder Audit-Logs bzw. Löschfristen verpflichtend werden (z. B. durch den Datenschutzbeauftragten oder Kundenanforderungen).

## Quellen
- [Claude Plans & Pricing](https://claude.com/pricing)
- [Setting up SSO for Claude](https://support.claude.com/en/articles/13132885-setting-up-single-sign-on-sso-for-claude-and-claude-console)

- [Move your personal Claude account to a Team or Enterprise organization](https://support.claude.com/en/articles/9267400-move-your-personal-claude-account-to-a-team-or-enterprise-organization)
- [Manage user feedback settings on Team and Enterprise plans](https://support.claude.com/en/articles/10504844-manage-user-feedback-settings-on-team-and-enterprise-plans)
- [Enterprise configuration for Claude Desktop](https://support.claude.com/en/articles/12622667-enterprise-configuration-for-claude-desktop)
- [Deploy managed settings (Claude Code)](https://code.claude.com/docs/en/managed-settings)
- [Data usage (Claude Code)](https://code.claude.com/docs/en/data-usage)
- [How long do you store my organization's data?](https://privacy.claude.com/en/articles/7996866-how-long-do-you-store-my-organization-s-data)
- [How do I view and sign your DPA?](https://privacy.claude.com/en/articles/7996862-how-do-i-view-and-sign-your-data-processing-addendum-dpa)
