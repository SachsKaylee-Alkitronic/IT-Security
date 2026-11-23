---
title: Dataview Beispiele
datum: 2026-11-23
autor: Kaylee Sachs (IT)
status: Test – Vergleich mit Tasks
tags: [obsidian, plugin-vergleich]
---

# Dataview Beispiele

Zum Vergleich mit [[Tasks Beispiele]]. Dataview fragt Frontmatter **und** Aufgaben ab. Abfragen werden beim Öffnen berechnet, die Datei selbst bleibt unverändert.

## 1. Alle Themen mit Status (aus dem Frontmatter)

Das kann nur Dataview. Damit würde sich die Statustabelle in [[00 Übersicht]] selbst pflegen.

```dataview
TABLE WITHOUT ID
  file.link AS "Notiz",
  replace(file.folder, "Themen/", "") AS "Bereich",
  status AS "Status",
  length(filter(file.tasks, (t) => !t.completed)) AS "Offen"
FROM "Themen"
SORT file.folder ASC, file.name ASC
```

## 2. Offene Punkte, die MCS betreffen

```dataview
TASK
FROM "Themen" OR "Mitschriften"
WHERE !completed AND contains(text, "MCS")
GROUP BY file.link
```

## 3. Offene Punkte eines Bereichs (Identität & Zugriff)

```dataview
TASK
FROM "Themen/Identität & Zugriff"
WHERE !completed
GROUP BY file.link
```

## 4. Zuletzt geänderte Notizen

```dataview
TABLE WITHOUT ID file.link AS "Notiz", file.mtime AS "Geändert"
FROM "Themen" OR "Mitschriften" OR "Anleitungen"
SORT file.mtime DESC
LIMIT 10
```
