---
title: PKI step-ca – Betrieb
datum: 2026-11-03
autor: Kaylee Sachs (IT)
quelle: PKI-Handoff (2026-11)
status: Betriebshandbuch
tags: [it-security, pki, step-ca, docker, runbook, backup]
---

# PKI step-ca – Betriebshandbuch

Technische Details zur internen PKI. Überblick, Status und Bewertung: [[PKI step-ca]]

> [!warning] Keine Geheimnisse in diese Notiz
> Passphrasen, Provisioner-Passwörter und private Schlüssel gehören **nicht** in den Vault (Git). Ablage: Bitwarden (IT) bzw. offline.

## Software

- Image: `smallstep/step-ca:0.30.2`, **absichtlich festgelegt**, nicht `latest`. Ein `docker compose pull` macht also kein ungeplantes Upgrade.
- Vor jedem Upgrade prüfen:
  - Release Notes von step-ca
  - Kompatibilität der `ca.json`
  - Datenbankmigrationen
  - vollständiges Backup des CA-Volumes
  - Restore-Test oder dokumentierter Rollback

## CA-Zertifikate und Schlüssel

| Artefakt | Ort | Bemerkung |
|---|---|---|
| `root_ca.crt` | in step-ca (`/home/step/certs/`), später per GPO verteilt | öffentlich, Trust Anchor |
| `root_ca.key` | **offline gesichert**, nicht auf dem Docker-Host | separat erstellt |
| `intermediate_ca.crt` | `/home/step/certs/` | „Alkitronic Infrastructure CA“, von der Root signiert |
| `intermediate_ca.key` | `/home/step/secrets/intermediate_ca_key` | passwortgeschützt |
| Passwortdatei | `/home/step/secrets/password` | Passphrase des Intermediate-Keys, `0600`, Verzeichnis `0700` |

Die Passwortdatei:
- darf nicht in Git, nicht in Dokumentation und nicht in die Compose-Datei
- muss wie der Intermediate-Key geschützt werden und gehört ins verschlüsselte CA-Backup

> [!important] Dateirechte sind keine Sicherheitsgrenze
> root und alle mit Docker-Rechten können das Volume in einen eigenen Container einbinden und alles lesen. **Docker-Zugriff = Zugriff auf die CA.**

## Initialisierung (wie aufgebaut)

`step ca init` kann keine vorhandene Intermediate CA übernehmen. Deshalb wurde zuerst eine temporäre Struktur erzeugt:

```bash
docker run --rm -it \
  -v /opt/pki/bootstrap:/home/step \
  smallstep/step-ca:0.30.2 \
  step ca init \
  --deployment-type standalone \
  --name "Alkitronic PKI" \
  --dns pki.internal.alkitronic.com \
  --address :9000 \
  --provisioner it@alkitronic.com \
  --acme
```

Angelegt wurden: Konfiguration, lokale Datenbank, JWK-Provisioner (`it@alkitronic.com`), ACME-Provisioner (`acme`) und temporäre Root-/Intermediate-Artefakte.

Die temporären CA-Artefakte wurden danach durch die Alkitronic-PKI ersetzt:

```text
/opt/pki/ca/root_ca.crt          -> /opt/pki/bootstrap/certs/root_ca.crt
/opt/pki/ca/intermediate_ca.crt  -> /opt/pki/bootstrap/certs/intermediate_ca.crt
/opt/pki/ca/intermediate_ca.key  -> /opt/pki/bootstrap/secrets/intermediate_ca_key
```

Der temporäre Root-Key wurde entfernt (`rm -f /opt/pki/bootstrap/secrets/root_ca_key`).

### Prüfung der Kette (durchgeführt, OK)

```bash
openssl verify \
  -CAfile /opt/pki/bootstrap/certs/root_ca.crt \
  /opt/pki/bootstrap/certs/intermediate_ca.crt
# -> intermediate_ca.crt: OK
```

- SHA-256 der öffentlichen Schlüssel aus `intermediate_ca.crt` und `intermediate_ca.key` verglichen: identisch.
- Intermediate-Key ließ sich mit der Passwortdatei entschlüsseln.

## Konfiguration `ca.json`

Im Container: `/home/step/config/ca.json`. Relevante Auszüge:

```json
{
  "root": "/home/step/certs/root_ca.crt",
  "crt": "/home/step/certs/intermediate_ca.crt",
  "key": "/home/step/secrets/intermediate_ca_key",
  "address": ":9000"
}
```

```json
{ "type": "ACME", "name": "acme" }
```

> [!warning] Nur Auszüge
> Die echte `ca.json` enthält weitere automatisch erzeugte Felder. **Nicht** durch diese Beispiele ersetzen. Nach jeder Änderung JSON-Syntax prüfen (z. B. `jq . ca.json`), bevor neu gestartet wird.

## Docker-Volume

- Named Volume `step_ca_data`, außerhalb von Compose angelegt (`docker volume create step_ca_data`), die vorbereitete Struktur wurde hineinkopiert.
- In Compose als `external: true`. Gewollt: `docker compose down` und `down -v` löschen es nicht, Container und CA-Daten haben getrennte Lebenszyklen.
- **Nie** löschen oder leer neu anlegen ohne verifiziertes Backup.

## Docker Compose

```yaml
services:
  step-ca:
    image: smallstep/step-ca:0.30.2
    container_name: step-ca
    restart: unless-stopped

    ports:
      - "9000:9000"

    volumes:
      - step_ca_data:/home/step

    command:
      - step-ca
      - /home/step/config/ca.json
      - --password-file
      - /home/step/secrets/password

volumes:
  step_ca_data:
    external: true
```

- `step-ca` muss im `command` als Programm stehen. `ca.json` ist ein Argument, keine ausführbare Datei.
- Port 9000 wird direkt auf dem Host veröffentlicht. Port 443 bleibt für Caddy frei.
- `DOCKER_STEPCA_INIT_*`-Variablen werden nicht mehr gebraucht.

## Start und Betrieb

```bash
docker compose up -d                       # starten
docker compose ps                          # Status
docker compose logs --tail=100 step-ca     # Logs
docker compose logs -f step-ca             # Logs fortlaufend
docker compose restart step-ca             # Neustart
docker compose down                        # stoppen
```

> [!danger] Nicht ohne gesonderte Prüfung
> `docker volume rm step_ca_data`

## Endpunkte

| Zweck | URL |
|---|---|
| CA | `https://pki.internal.alkitronic.com:9000` |
| Health | `https://pki.internal.alkitronic.com:9000/health` → `{"status":"ok"}` |
| ACME-Verzeichnis | `https://pki.internal.alkitronic.com:9000/acme/acme/directory` |

```bash
curl --cacert /pfad/zu/root_ca.crt https://pki.internal.alkitronic.com:9000/health
curl --cacert /pfad/zu/root_ca.crt https://pki.internal.alkitronic.com:9000/acme/acme/directory
```

Beide Tests waren erfolgreich. Das ACME-Verzeichnis liefert u. a. `newNonce`, `newAccount`, `newOrder`, `revokeCert`.

## Backup-Konzept

*Vorschlag 2026-11-05, noch nicht umgesetzt.*

`docker01` läuft als VM auf dem Hyper-V-Server, der bereits automatisch gesichert wird. Damit steckt das Volume `step_ca_data` schon im VM-Backup. Geplant sind zwei Schichten:

| Schicht | Was | Wofür | Häufigkeit |
|---|---|---|---|
| 1. VM-Backup (vorhanden) | ganze VM `docker01` inkl. Volume, Compose-Datei, `root_ca.crt` | normaler Restore (VM defekt, Fehlbedienung) | automatisch |
| 2. Verschlüsselte CA-Kopie (neu) | nur `config`, `certs`, `secrets`, `templates` aus dem Volume, ohne Datenbank | Totalverlust inkl. Hyper-V-Backups (z. B. Ransomware), Umzug der CA auf eine andere VM | nach jeder Änderung an der CA, offline bei der Root |

**Warum die Datenbank in Schicht 2 fehlen darf:** Sie enthält nur ausgestellte Zertifikate und ACME-Konten. Fehlt sie, legt step-ca eine neue an (im Restore-Test bestätigen). Caddy holt sich dann einfach neue Zertifikate.

**Zu Schicht 1 klären (MCS):**
- Welche Software, wohin wird gesichert, wie oft, wie lange aufbewahrt?
- Sind die Sicherungen verschlüsselt, und wer hat Zugriff? Das VM-Backup enthält Intermediate-Schlüssel **und** Passwortdatei. Wer an die Sicherungen kommt, kann Zertifikate für interne Namen ausstellen (durch die Name Constraints auf `internal.alkitronic.com` und `alkitronic.local` begrenzt).
- Gibt es eine Kopie offline oder unveränderbar?
- Sind die Hyper-V-Integrationsdienste in `docker01` aktiv (`systemctl status hv-vss-daemon`)? Dann ist die Sicherung dateisystemkonsistent, sonst nur absturzkonsistent. Für die CA-Dateien unkritisch, für die Datenbank meist auch.

### Schicht 2: verschlüsselte CA-Kopie erstellen

Kein Stoppen nötig, die Dateien ändern sich nur bei Konfigurationsänderungen. `age` ggf. installieren (`apt install age`).

```bash
cd /opt/pki
docker run --rm -v step_ca_data:/source:ro -v "$PWD":/backup alpine:3.22 \
  sh -c 'cd /source && tar czf /backup/step-ca-config.tar.gz config certs secrets templates'
age -p -o "step-ca-config-$(date +%F).tar.gz.age" step-ca-config.tar.gz
shred -u step-ca-config.tar.gz
```

- Passphrase in Bitwarden (IT) ablegen, **nicht** dieselbe wie für den Intermediate-Schlüssel.
- Die `.age`-Datei zusammen mit der Root offline ablegen, danach auf `docker01` löschen.

### Restore-Tests

**Schicht 1:** VM-Backup von `docker01` als **Kopie** an einem isolierten virtuellen Switch (privat, ohne Verbindung zum Firmennetz) wiederherstellen, damit IP und Name nicht mit dem echten `docker01` kollidieren. Dann in der Kopie:

```bash
cd /opt/pki && docker compose up -d && docker compose ps
curl --resolve pki.internal.alkitronic.com:9000:127.0.0.1 \
  --cacert /opt/pki/root_ca.crt https://pki.internal.alkitronic.com:9000/health
docker exec -it step-ca step ca certificate test.internal.alkitronic.com /tmp/t.crt /tmp/t.key \
  --provisioner it@alkitronic.com --ca-url https://127.0.0.1:9000
```

Danach die wiederhergestellte VM samt Dateien löschen, sie enthält eine Kopie des Schlüssels.

**Schicht 2:** In derselben Test-VM ein leeres Volume anlegen, die entschlüsselte Kopie einspielen und starten:

```bash
age -d -o step-ca-config.tar.gz step-ca-config-<datum>.tar.gz.age
docker compose down
docker volume rm step_ca_data && docker volume create step_ca_data   # nur in der Test-VM!
docker run --rm -v step_ca_data:/target -v "$PWD":/backup:ro alpine:3.22 \
  sh -c 'cd /target && tar xzf /backup/step-ca-config.tar.gz && chown -R 1000:1000 /target'
docker compose up -d && docker compose logs --tail=30 step-ca
```

Danach Health-Check und Testzertifikat wie oben.

## Backup

Das Volume enthält die komplette operative CA. Zu sichern: `/home/step/config/`, `/home/step/certs/`, `/home/step/secrets/`, `/home/step/db/`
(also `ca.json`, Root- und Intermediate-Zertifikat, privater Intermediate-Key, Passwortdatei, Provisioner, Datenbank mit ausgestellten und widerrufenen Zertifikaten).

Konsistentes Offline-Backup (Beispiel):

```bash
docker compose down

mkdir -p /opt/backups/step-ca
chmod 700 /opt/backups/step-ca

docker run --rm \
  -v step_ca_data:/source:ro \
  -v /opt/backups/step-ca:/backup \
  alpine:3.22 \
  sh -c 'cd /source && tar czf /backup/step_ca_data.tar.gz .'

docker compose up -d
```

Das Archiv enthält hochsensibles Schlüsselmaterial. Es muss verschlüsselt, zugriffsbeschränkt, ins zentrale Backup aufgenommen und auf Wiederherstellbarkeit getestet werden. **Ein Backup gilt erst nach erfolgreichem Restore-Test als belastbar.**

## Wiederherstellung

1. Docker und Docker Compose installieren
2. Compose-Datei bereitstellen
3. Leeres Volume anlegen: `docker volume create step_ca_data`
4. Backup zurückspielen:
   ```bash
   docker run --rm \
     -v step_ca_data:/target \
     -v /opt/backups/step-ca:/backup:ro \
     alpine:3.22 \
     sh -c 'cd /target && tar xzf /backup/step_ca_data.tar.gz'
   ```
5. Eigentümer und Rechte passend zur UID des step-ca-Containers korrigieren
6. Container starten
7. Health-Endpunkt und ACME-Verzeichnis prüfen
8. Testzertifikat ausstellen und validieren

## Bestandsaufnahme

*Ergänzt 2026-11-03 im Rahmen der [[PKI step-ca#Bewertung|Bewertung]]. Noch nicht ausgeführt.*

Kette prüfen, die der Server ausliefert (erwartet: zwei Zertifikate, Leaf „Step Online CA“ und „Alkitronic Infrastructure CA“; die Root wird bewusst nicht mitgesendet):

```bash
openssl s_client -connect pki.internal.alkitronic.com:9000 -showcerts </dev/null 2>/dev/null | grep -E '^ *[0-9] s:|i:'
```

```bash
# Laufzeit, Schlüsseltyp, Beschränkungen von Root und Intermediate
openssl x509 -in root_ca.crt -noout -subject -dates \
  -ext basicConstraints,keyUsage,nameConstraints
openssl x509 -in intermediate_ca.crt -noout -subject -issuer -dates \
  -ext basicConstraints,keyUsage,nameConstraints
openssl x509 -in intermediate_ca.crt -noout -text | grep "Public Key Algorithm"

# Liegen noch Schlüsselkopien auf dem Host?
sudo find / -xdev \( -name '*root_ca*key*' -o -name '*intermediate_ca*key*' \
  -o -path '*/secrets/password' \) 2>/dev/null

# Wer hat Docker-Rechte? Hat ein Container den Docker-Socket?
getent group docker
docker ps -q | xargs docker inspect \
  --format '{{.Name}} {{range .Mounts}}{{.Source}} {{end}}' | grep docker.sock

# Ist Port 9000 von außerhalb des Server-Netzes erreichbar? (von einem Client aus)
curl -sk https://pki.internal.alkitronic.com:9000/health
```

## Name Constraints für das Intermediate

*Anleitung 2026-11-03. **Umgesetzt 2026-11-03**, step-ca läuft mit dem neuen Intermediate.* Das bisherige Intermediate wurde ohne Beschränkung ausgestellt (auf Windows, PowerShell):
`step certificate create "Alkitronic Infrastructure CA" intermediate_ca.crt intermediate_ca.key --profile intermediate-ca --ca .\root_ca.crt --ca-key .\root_ca.key`
Das Profil `intermediate-ca` setzt nur `certSign`/`crlSign` und `maxPathLen 0`, **keine** Name Constraints.

> [!important] Neuer Schlüssel, alter wird vernichtet
> Das alte Zertifikat bleibt gültig, weil es keine Sperrliste der Root gibt. Mit dem **alten Schlüssel** könnte man also weiterhin unbeschränkt ausstellen. Deshalb: neues Schlüsselpaar erzeugen (nicht `--key` mit dem alten Schlüssel) und **alle** Kopien des alten Schlüssels löschen. Neue Passphrase vergeben.

### 1. Vorlage erstellen (Offline-Rechner, PowerShell)

Als ASCII speichern. PowerShell 5.1 schreibt sonst UTF-16 bzw. UTF-8 mit BOM, und step kann die Datei nicht lesen.

```powershell
@'
{
  "subject": {{ toJson .Subject }},
  "keyUsage": ["certSign", "crlSign"],
  "basicConstraints": { "isCA": true, "maxPathLen": 0 },
  "nameConstraints": {
    "critical": true,
    "permittedDNSDomains": ["internal.alkitronic.com", "alkitronic.local"],
    "excludedIPRanges": ["0.0.0.0/0", "::/0"]
  }
}
'@ | Set-Content -Encoding ascii .\intermediate-nc.tpl
```

- `internal.alkitronic.com` erlaubt die Domain selbst und alle Subdomains.
- `alkitronic.local` nur für Fälle wie RDP auf `terminal01.alkitronic.local`. Ohne Bedarf weglassen.
- `excludedIPRanges` verbietet Zertifikate auf IP-Adressen. Ohne IP-Eintrag wären IP-Adressen **unbeschränkt**. Werden IP-Zertifikate gebraucht, stattdessen `"permittedIPRanges": ["<internes Netz>/xx"]`.

### 2. Neues Intermediate ausstellen

```powershell
step certificate create "Alkitronic Infrastructure CA" `
  .\intermediate_ca_nc.crt .\intermediate_ca_nc.key `
  --template .\intermediate-nc.tpl `
  --ca .\root_ca.crt --ca-key .\root_ca.key `
  --not-after 43800h
```

- Fragt nach der Passphrase der Root und nach einer **neuen** Passphrase für den neuen Schlüssel (in Bitwarden ablegen).
- Laufzeit: `43800h` = 5 Jahre. Nicht länger als die Root.

### 3. Prüfen

```powershell
step certificate inspect .\intermediate_ca_nc.crt     # "X509v3 Name Constraints: critical"
step certificate verify .\intermediate_ca_nc.crt --roots .\root_ca.crt
```

### 4. Auf dem Docker-Host einspielen

Vorher ein Backup des Volumes (siehe [[#Backup]]).

Übertragung vom Windows-Rechner (OpenSSH ist ab Windows 10 enthalten):

```powershell
ssh <user>@<docker-host> "mkdir -m 700 ~/nc-import"
scp .\intermediate_ca_nc.crt .\intermediate_ca_nc.key <user>@<docker-host>:~/nc-import/
```

Auf dem Docker-Host im Verzeichnis der `docker-compose.yml` (unten steht `/root/nc-import` für das Importverzeichnis, ggf. anpassen):

```bash
docker compose down

# UID/GID der vorhandenen Dateien ermitteln (meist 1000:1000)
docker run --rm -v step_ca_data:/home/step alpine:3.22 ls -ln /home/step/secrets

docker run --rm \
  -v step_ca_data:/home/step \
  -v /root/nc-import:/import:ro \
  alpine:3.22 sh -c '
    cp /import/intermediate_ca_nc.crt /home/step/certs/intermediate_ca.crt &&
    cp /import/intermediate_ca_nc.key /home/step/secrets/intermediate_ca_key &&
    chown 1000:1000 /home/step/certs/intermediate_ca.crt /home/step/secrets/intermediate_ca_key &&
    chmod 600 /home/step/secrets/intermediate_ca_key'

# Neue Passphrase in die Passwortdatei (ohne Anzeige, ohne Zeilenumbruch)
docker run --rm -it -v step_ca_data:/home/step alpine:3.22 sh -c '
  read -rs -p "Neue Passphrase: " P; echo;
  printf "%s" "$P" > /home/step/secrets/password &&
  chown 1000:1000 /home/step/secrets/password &&
  chmod 600 /home/step/secrets/password'

docker compose up -d
docker compose logs --tail=50 step-ca
```

Die Dateinamen bleiben gleich, `ca.json` muss nicht geändert werden.

### 5. Testen

```bash
curl --cacert root_ca.crt https://pki.internal.alkitronic.com:9000/health

# Erlaubter Name: muss klappen
docker exec -it step-ca step ca certificate test.internal.alkitronic.com \
  /tmp/ok.crt /tmp/ok.key --provisioner it@alkitronic.com

# Nicht erlaubter Name: Ausstellung wird abgelehnt ODER die Prüfung scheitert
docker exec -it step-ca step ca certificate www.example.com \
  /tmp/bad.crt /tmp/bad.key --provisioner it@alkitronic.com
docker exec step-ca sh -c 'cat /tmp/bad.crt' > bad.crt
openssl verify -CAfile root_ca.crt -untrusted intermediate_ca.crt bad.crt
# erwartet: "permitted subtree violation" o. ä.
```

Zum Schluss in einer Windows-Shell auf einem Test-PC mit importierter Root: `certutil -verify -urlfetch ok.crt` (OK) und `bad.crt` (Fehler).

### 6. Alten Schlüssel vernichten

Alle Kopien von `intermediate_ca.key` (alt) löschen:
- Offline-Rechner (Ordner, in dem das alte Intermediate erstellt wurde)
- Docker-Host: `/opt/pki/ca/`, `/opt/pki/bootstrap/secrets/`
- alte Backups des Volumes
- Importverzeichnis `~/nc-import/` nach dem Einspielen (`shred -u`)

Linux: `shred -u <datei>`. Windows: `sdelete` (Sysinternals). Auf SSDs ist sicheres Löschen nicht garantiert. Entscheidend ist, dass die Datenträger verschlüsselt sind (BitLocker/LUKS).

> [!note] Strengere Variante
> Die Root ist noch nicht per GPO verteilt. Bestehen Zweifel, ob alle Kopien des alten Schlüssels erwischt wurden, kann man jetzt noch eine **neue Root** erzeugen. Dann ist die alte Kette komplett wertlos.

## Policy in step-ca

*Stand 2026-11-03: **umgesetzt und getestet.***

**Erkenntnis aus dem Test:** Das selbst betriebene step-ca kennt Policies **nur auf Ebene der gesamten CA** (`authority.policy`). Policies je Provisioner gibt es nur im gehosteten Smallstep Certificate Manager. Ein Schlüssel `policy` am Provisioner wird ohne Fehlermeldung ignoriert. Die CLI-Befehle (`step ca policy …`, `--x509-allow-dns`) brauchen Remote-Management. Ein Wildcard in der Policy deckt **genau eine** Ebene ab: `*.internal.alkitronic.com` erlaubt `a.internal…`, aber nicht `a.b.internal…` und nicht `internal.alkitronic.com` selbst. Geprüft wird direkt vor dem Signieren, bei ACME also beim Abschluss der Bestellung.

**Umsetzung in zwei Schichten:**
1. **Policy für die ganze CA:** nur `*.internal.alkitronic.com` und `*.alkitronic.local`, keine Wildcard-Zertifikate.
2. **Vorlage am ACME-Provisioner:** lehnt alles außer `*.internal.alkitronic.com` ab und stellt nur Serverzertifikate aus (`serverAuth`).

Vorlage `acme.tpl`:

```
{{- range .SANs }}
  {{- if not (and (eq .Type "dns") (hasSuffix ".internal.alkitronic.com" .Value)) }}
    {{- fail (printf "Name %s ist fuer ACME nicht erlaubt" .Value) }}
  {{- end }}
{{- end }}
{
  "subject": {{ toJson .Subject }},
  "sans": {{ toJson .SANs }},
{{- if typeIs "*rsa.PublicKey" .Insecure.CR.PublicKey }}
  "keyUsage": ["keyEncipherment", "digitalSignature"],
{{- else }}
  "keyUsage": ["digitalSignature"],
{{- end }}
  "extKeyUsage": ["serverAuth"]
}
```

Umsetzung auf dem Docker-Host (Vorlage als `acme.tpl` im aktuellen Verzeichnis):

```bash
docker run --rm -v step_ca_data:/home/step -v "$PWD":/work alpine:3.22 \
  cp /home/step/config/ca.json /work/ca.json
cp ca.json ca.json.bak

jq '
  .authority.policy = {"x509":{"allow":{"dns":["*.internal.alkitronic.com","*.alkitronic.local"]},"allowWildcardNames":false}}
| .authority.provisioners |= map(del(.policy))
| (.authority.provisioners[] | select(.type=="ACME")).options.x509.templateFile = "/home/step/templates/x509/acme.tpl"
' ca.json > ca.new.json && jq -e . ca.new.json >/dev/null && echo "JSON OK"

jq '{policy: .authority.policy, prov: [.authority.provisioners[] | {type, name, options}]}' ca.new.json

docker run --rm -v step_ca_data:/home/step -v "$PWD":/work:ro alpine:3.22 sh -c '
  mkdir -p /home/step/templates/x509 &&
  cp /work/acme.tpl /home/step/templates/x509/acme.tpl &&
  cp /work/ca.new.json /home/step/config/ca.json &&
  chown -R 1000:1000 /home/step/templates /home/step/config/ca.json'

docker compose logs step-ca > /root/step-ca-$(date +%F-%H%M).log
docker compose restart step-ca && docker compose logs --tail=20 step-ca
shred -u ca.json ca.json.bak ca.new.json
```

Tests (Hosts-Trick für ACME: Namen im Container auf 127.0.0.1, Test als root; zum Schluss `docker compose down && up -d`):

| Test | Provisioner | Erwartung |
|---|---|---|
| `test.alkitronic.local` | acme | abgelehnt (Vorlage) |
| `test2.internal.alkitronic.com` | acme | ausgestellt, nur `serverAuth` |
| `test.alkitronic.local` | it@alkitronic.com | ausgestellt |
| `www.example.com` | it@alkitronic.com | abgelehnt (Policy) |
| `a.b.internal.alkitronic.com` | it@alkitronic.com | abgelehnt (nur eine Ebene) |

**Testergebnis 2026-11-03:** alle Erwartungen erfüllt.
- ACME `test.alkitronic.local`: abgelehnt. Der Client meldet nur „The server experienced an internal error“, so erscheint ein `fail` aus der Vorlage bei ACME. Der eigentliche Grund steht im step-ca-Log.
- JWK `a.b.internal…`: „dns name … not allowed“, die CA-Policy wirkt.
- JWK `www.example.com`: wird schon von den Name Constraints abgelehnt („not permitted by any constraint“).
- `step certificate inspect` auf im Container als root erzeugte Dateien ebenfalls mit `-u 0` ausführen.

Die Policy wirkt nur, solange step-ca nicht umgangen wird. Bei gestohlenem Schlüssel schützen nur die Name Constraints.
