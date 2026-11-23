---
title: Tasks Beispiele
datum: 2026-11-23
autor: Kaylee Sachs (IT)
status: Test – Vergleich mit Dataview
tags: [obsidian, plugin-vergleich]
---

# Tasks Beispiele

Zum Vergleich mit [[Dataview Beispiele]]. Tasks fragt **nur Aufgaben** ab (Checkbox-Zeilen), dafür mit mehr Komfort: abhaken direkt in der Abfrage, Fälligkeitsdaten, Prioritäten, wiederkehrende Aufgaben.

## 1. Alle Themen mit Status

Nicht möglich. Tasks liest kein Frontmatter.

## 2. Offene Punkte, die MCS betreffen

```tasks
not done
(path includes Themen) OR (path includes Mitschriften)
description includes MCS
group by filename
```

## 3. Offene Punkte eines Bereichs (Identität & Zugriff)

```tasks
not done
path includes Themen/Identität & Zugriff
group by filename
```

## 4. Alle offenen Punkte nach Bereich

```tasks
not done
path includes Themen
group by folder
group by filename
short mode
```

## Was Tasks zusätzlich kann (bei Bedarf)

Daten und Prioritäten werden als Zeichen an die Aufgabe gehängt, z. B. `- [ ] LAPS-GPO anlegen 📅 2026-12-15 ⏫`. Damit gehen Abfragen wie `due before next week` oder `sort by priority`. Das Plugin hilft beim Eintragen (Befehl „Tasks: Create or edit task“).

```tasks
not done
due before in 14 days
sort by due
```
