---
title: PKI step-ca – Betrieb
datum: 2026-11-06
autor: Kaylee Sachs (IT)
status: Betriebshandbuch
tags: [it-security, pki, step-ca, docker, runbook, backup]
---

# PKI step-ca – Betriebshandbuch

Technische Details zur internen PKI auf `docker01`. Überblick, Regeln und offene Risiken: [[PKI step-ca]]

> [!warning] Keine Geheimnisse in diese Notiz
> Passphrasen, Provisioner-Passwörter und private Schlüssel gehören **nicht** in den Vault (Git). Ablage: Bitwarden (IT) bzw. offline.

## Software

- Image `smallstep/step-ca:0.30.2`, **absichtlich festgelegt**, nicht `latest`. `docker compose pull` macht kein ungeplantes Upgrade.
- Vor jedem Upgrade prüfen: Release Notes, Kompatibilität der `ca.json`, Datenbankmigrationen, aktuelles Backup, Restore-Test oder Rollback-Plan.

## Dateien

Volume `step_ca_data`, im Container unter `/home/step`:

| Pfad | Inhalt |
|---|---|
| `config/ca.json` | Konfiguration inkl. Provisioner und Policy |
| `certs/root_ca.crt` | Root-Zertifikat (öffentlich) |
| `certs/intermediate_ca.crt` | Intermediate „Alkitronic Infrastructure CA“ mit Name Constraints |
| `secrets/intermediate_ca_key` | privater Intermediate-Schlüssel, passwortgeschützt, `0600` |
| `secrets/password` | Passphrase des Intermediate-Schlüssels, `0600`, Verzeichnis `0700` |
| `templates/x509/acme.tpl` | Vorlage des ACME-Provisioners |
| `db/` | Datenbank: ausgestellte Zertifikate, ACME-Konten |

Dateien gehören UID/GID `1000:1000` (Benutzer `step` im Container).

Außerhalb des Volumes auf `docker01`: `/opt/pki/compose.yaml`, `/opt/pki/root_ca.crt` (öffentlich, für Tests und Caddy).

Nicht auf `docker01`: der private Root-Schlüssel (offline).

> [!important] Dateirechte sind keine Sicherheitsgrenze
> root und alle mit Docker-Rechten können das Volume in einen eigenen Container einbinden und alles lesen. **Docker-Zugriff = Zugriff auf die CA.**

## Docker Compose

`/opt/pki/compose.yaml`:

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
    networks:
      default:
      proxy:
        aliases:
          - pki.internal.alkitronic.com

volumes:
  step_ca_data:
    external: true

networks:
  proxy:
    external: true
```

- `step-ca` muss im `command` als Programm stehen, `ca.json` ist ein Argument.
- Das Volume ist `external`: `docker compose down` (auch `-v`) löscht es nicht.
- Netz `proxy` und Alias: Caddy erreicht die CA im Docker-Netz, siehe [[Caddy Reverse Proxy]].

## Konfiguration `ca.json`

Relevante Teile (die echte Datei enthält weitere, automatisch erzeugte Felder):

```json
{
  "root": "/home/step/certs/root_ca.crt",
  "crt": "/home/step/certs/intermediate_ca.crt",
  "key": "/home/step/secrets/intermediate_ca_key",
  "address": ":9000",
  "dnsNames": ["pki.internal.alkitronic.com"],
  "authority": {
    "policy": {
      "x509": {
        "allow": { "dns": ["*.internal.alkitronic.com", "*.alkitronic.local"] },
        "allowWildcardNames": false
      }
    },
    "provisioners": [
      { "type": "JWK", "name": "it@alkitronic.com", "key": { "...": "..." }, "encryptedKey": "..." },
      { "type": "ACME", "name": "acme",
        "options": { "x509": { "templateFile": "/home/step/templates/x509/acme.tpl" } } }
    ]
  }
}
```

**Wichtig zur Policy:**
- Das selbst betriebene step-ca kennt Policies **nur für die ganze CA** (`authority.policy`). Ein Schlüssel `policy` direkt am Provisioner wird **ohne Fehlermeldung ignoriert**. Die CLI-Befehle (`step ca policy …`, `--x509-allow-dns`) setzen Remote-Management voraus, das nicht aktiv ist.
- Ein Wildcard deckt genau eine Ebene ab: `*.internal.alkitronic.com` erlaubt `a.internal…`, nicht `a.b.internal…` und nicht `internal.alkitronic.com` selbst.
- Geprüft wird direkt vor dem Signieren, bei ACME also beim Abschluss der Bestellung.
- Beschränkungen nur für ACME stehen deshalb in der Vorlage.

## ACME-Vorlage

`/home/step/templates/x509/acme.tpl`:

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

- Lehnt jeden Namen außerhalb von `.internal.alkitronic.com` ab, auch IP-Adressen.
- Stellt nur Serverzertifikate aus.
- Eine Ablehnung sieht der ACME-Client nur als „The server experienced an internal error“ (HTTP 500). Der Grund steht im step-ca-Log („… ist fuer ACME nicht erlaubt“).

## Betrieb

Im Verzeichnis `/opt/pki`:

```bash
docker compose up -d                       # starten
docker compose ps                          # Status
docker compose logs --tail=100 step-ca     # Logs
docker compose logs -f step-ca             # Logs fortlaufend
docker compose restart step-ca             # Neustart, lädt ca.json neu
docker compose down                        # stoppen
```

- step-ca liest `ca.json` nur beim Start. Nach Änderungen neu starten.
- Docker-Logs gehören zum Container. `docker compose down && up -d` erzeugt ihn neu, die Logs sind dann weg. Vorher bei Bedarf sichern: `docker compose logs step-ca > /root/step-ca-$(date +%F-%H%M).log`

> [!danger] Nicht ohne gesonderte Prüfung
> `docker volume rm step_ca_data`

## Endpunkte

| Zweck | URL |
|---|---|
| CA | `https://pki.internal.alkitronic.com:9000` |
| Health | `https://pki.internal.alkitronic.com:9000/health` → `{"status":"ok"}` |
| ACME-Verzeichnis | `https://pki.internal.alkitronic.com:9000/acme/acme/directory` |

Das eigene TLS-Zertifikat von step-ca heißt „Step Online CA“ (Standardname), läuft 24 h und wird automatisch erneuert. step-ca sendet es zusammen mit dem Intermediate, die Root wird nie mitgesendet.

## Prüfen

```bash
# Erreichbarkeit
curl --cacert /opt/pki/root_ca.crt https://pki.internal.alkitronic.com:9000/health

# Ausgelieferte Kette: erwartet 0 = Step Online CA, 1 = Alkitronic Infrastructure CA
openssl s_client -connect pki.internal.alkitronic.com:9000 -showcerts </dev/null 2>/dev/null | grep -E '^ *[0-9] s:|i:'

# Root und Intermediate: Laufzeit, Beschränkungen
docker run --rm -v step_ca_data:/home/step:ro alpine:3.22 cat /home/step/certs/intermediate_ca.crt > /tmp/intermediate_ca.crt
openssl x509 -in /opt/pki/root_ca.crt -noout -subject -dates
openssl x509 -in /tmp/intermediate_ca.crt -noout -subject -issuer -dates -ext basicConstraints,nameConstraints

# Aktive Policy und Provisioner
docker exec step-ca cat /home/step/config/ca.json | jq '{policy: .authority.policy, prov: [.authority.provisioners[] | {type, name, options}]}'

# Docker-Rechte, Docker-Socket in Containern
getent group docker
docker ps -q | xargs docker inspect --format '{{.Name}} {{range .Mounts}}{{.Source}} {{end}}' | grep docker.sock
```

Im Zertifikat-Viewer des Browsers erscheinen die Name Constraints des Intermediate nur als Hex-Daten. Erwarteter Inhalt: erlaubt DNS `internal.alkitronic.com`, `alkitronic.local`; ausgeschlossen IP `0.0.0.0/0`, `::/0`.

### Testzertifikate

Über JWK (fragt nach dem Provisioner-Passwort):

```bash
docker exec -it step-ca step ca certificate test.internal.alkitronic.com /tmp/t.crt /tmp/t.key --provisioner it@alkitronic.com
```

Über ACME ohne DNS-Eintrag: Namen im Container auf `127.0.0.1` zeigen lassen und als root testen (der Testclient belegt Port 80):

```bash
docker exec -u 0 step-ca sh -c 'echo "127.0.0.1 test.alkitronic.local test2.internal.alkitronic.com" >> /etc/hosts'
docker exec -u 0 -it step-ca step ca certificate test2.internal.alkitronic.com /tmp/f.crt /tmp/f.key --provisioner acme
docker exec -u 0 step-ca step certificate inspect /tmp/f.crt
docker compose logs step-ca --since 5m | grep -iE "error|fail|erlaubt"   # vor dem Neuerzeugen!
docker compose down && docker compose up -d                            # Hosts-Eintrag entfernen
```

Erwartetes Verhalten:

| Name | Provisioner | Ergebnis |
|---|---|---|
| `test2.internal.alkitronic.com` | acme | ausgestellt, nur `serverAuth` |
| `test.alkitronic.local` | acme | abgelehnt (Vorlage) |
| `test.alkitronic.local` | it@alkitronic.com | ausgestellt |
| `a.b.internal.alkitronic.com` | it@alkitronic.com | abgelehnt (Policy: „dns name … not allowed“) |
| `www.example.com` | it@alkitronic.com | abgelehnt (Name Constraints: „not permitted by any constraint“) |

## Konfiguration ändern

`ca.json` aus dem Volume holen, mit `jq` ändern, prüfen, zurückspielen:

```bash
cd /opt/pki
docker run --rm -v step_ca_data:/home/step -v "$PWD":/work alpine:3.22 cp /home/step/config/ca.json /work/ca.json
cp ca.json ca.json.bak

jq '<änderung>' ca.json > ca.new.json && jq -e . ca.new.json >/dev/null && echo "JSON OK"

docker run --rm -v step_ca_data:/home/step -v "$PWD":/work:ro alpine:3.22 sh -c \
  'cp /work/ca.new.json /home/step/config/ca.json && chown 1000:1000 /home/step/config/ca.json'
docker compose logs step-ca > /root/step-ca-$(date +%F-%H%M).log
docker compose restart step-ca && docker compose logs --tail=20 step-ca

shred -u ca.json ca.json.bak ca.new.json   # enthält den verschlüsselten JWK-Schlüssel
```

Beispiel, mit dem Policy und ACME-Vorlage gesetzt sind:

```bash
jq '
  .authority.policy = {"x509":{"allow":{"dns":["*.internal.alkitronic.com","*.alkitronic.local"]},"allowWildcardNames":false}}
| (.authority.provisioners[] | select(.type=="ACME")).options.x509.templateFile = "/home/step/templates/x509/acme.tpl"
' ca.json > ca.new.json
```

Danach die Tests aus [[#Testzertifikate]] wiederholen.

## Backup

`docker01` ist eine VM auf dem Hyper-V-Server und wird dort automatisch gesichert. Das Konzept hat zwei Schichten:

| Schicht | Inhalt | Zweck | Häufigkeit | Stand |
|---|---|---|---|---|
| 1. VM-Backup | ganze VM `docker01` inkl. Volume, Compose-Dateien, `root_ca.crt` | normaler Restore | automatisch | vorhanden, Details in Klärung |
| 2. Verschlüsselte CA-Kopie | `config`, `certs`, `secrets`, `templates` aus dem Volume, ohne Datenbank | Totalverlust inkl. Hyper-V-Backups, Umzug der CA | nach jeder Änderung an der CA | noch nicht angelegt |

- Die Datenbank fehlt in Schicht 2 absichtlich: Sie enthält nur ausgestellte Zertifikate und ACME-Konten. Ohne sie legt step-ca eine neue an (im Restore-Test bestätigen), Caddy holt neue Zertifikate.
- Das VM-Backup enthält Intermediate-Schlüssel **und** Passwortdatei. Wer Zugriff auf die Sicherungen hat, kann Zertifikate für interne Namen ausstellen.

**Zu Schicht 1 zu klären:** Software, Ziel, Häufigkeit, Aufbewahrung, Verschlüsselung, Zugriff, Offline- oder unveränderbare Kopie, letzter Restore-Test. In `docker01` prüfen: `systemctl status hv-vss-daemon` (aktiv = dateisystemkonsistente Sicherung).

### Schicht 2 erstellen

Kein Stoppen nötig. `age` ggf. installieren (`apt install age`).

```bash
cd /opt/pki
docker run --rm -v step_ca_data:/source:ro -v "$PWD":/backup alpine:3.22 \
  sh -c 'cd /source && tar czf /backup/step-ca-config.tar.gz config certs secrets templates'
age -p -o "step-ca-config-$(date +%F).tar.gz.age" step-ca-config.tar.gz
shred -u step-ca-config.tar.gz
```

- Eigene Passphrase (nicht die des Intermediate-Schlüssels), in Bitwarden (IT).
- Die `.age`-Datei offline bei der Root ablegen, danach auf `docker01` löschen.

## Wiederherstellung

### Aus dem VM-Backup (Schicht 1)

VM wie jede andere aus dem Hyper-V-Backup wiederherstellen, danach [[#Prüfen]].

**Restore-Test:** als **Kopie** an einem isolierten virtuellen Switch (ohne Verbindung zum Firmennetz) wiederherstellen, damit IP und Name nicht mit `docker01` kollidieren:

```bash
cd /opt/pki && docker compose up -d && docker compose ps
curl --resolve pki.internal.alkitronic.com:9000:127.0.0.1 \
  --cacert /opt/pki/root_ca.crt https://pki.internal.alkitronic.com:9000/health
docker exec -it step-ca step ca certificate test.internal.alkitronic.com /tmp/t.crt /tmp/t.key \
  --provisioner it@alkitronic.com --ca-url https://127.0.0.1:9000
```

Die Kopie danach löschen, sie enthält den Schlüssel.

### Aus der CA-Kopie (Schicht 2)

Auf einem Docker-Host mit `/opt/pki/compose.yaml` und Netz `proxy`:

```bash
age -d -o step-ca-config.tar.gz step-ca-config-<datum>.tar.gz.age
docker volume create step_ca_data
docker run --rm -v step_ca_data:/target -v "$PWD":/backup:ro alpine:3.22 \
  sh -c 'cd /target && tar xzf /backup/step-ca-config.tar.gz && chown -R 1000:1000 /target'
shred -u step-ca-config.tar.gz
cd /opt/pki && docker compose up -d && docker compose logs --tail=30 step-ca
```

Danach [[#Prüfen]] und ein Testzertifikat.

## Intermediate neu ausstellen

Nötig vor Ablauf des Intermediate oder nach einem Verdacht auf Kompromittierung. Immer mit **neuem Schlüssel** und Name Constraints. Das alte Zertifikat bleibt bis zum Ablauf gültig (keine Sperrliste der Root), mit dem alten Schlüssel könnte man also weiter ausstellen.

### 1. Vorlage (Offline-Rechner mit der Root, PowerShell)

Als ASCII speichern, PowerShell 5.1 schreibt sonst UTF-16 bzw. UTF-8 mit BOM.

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

- `permittedDNSDomains` erlaubt die Domain und alle Subdomains.
- Ohne `excludedIPRanges` wären IP-Adressen **unbeschränkt**.
- Das Profil `intermediate-ca` von `step` setzt **keine** Name Constraints, deshalb die eigene Vorlage.

### 2. Ausstellen und prüfen

```powershell
step certificate create "Alkitronic Infrastructure CA" `
  .\intermediate_ca_nc.crt .\intermediate_ca_nc.key `
  --template .\intermediate-nc.tpl `
  --ca .\root_ca.crt --ca-key .\root_ca.key `
  --not-after 43800h

step certificate inspect .\intermediate_ca_nc.crt     # "X509v3 Name Constraints: critical"
step certificate verify .\intermediate_ca_nc.crt --roots .\root_ca.crt
```

- Neue Passphrase für den neuen Schlüssel (Bitwarden).
- `43800h` = 5 Jahre, nicht länger als die Root.

### 3. Auf docker01 einspielen

```powershell
ssh <user>@docker01 "mkdir -m 700 ~/nc-import"
scp .\intermediate_ca_nc.crt .\intermediate_ca_nc.key <user>@docker01:~/nc-import/
```

Auf `docker01` (mit `sudo`: vollen Pfad statt `~` verwenden):

```bash
cd /opt/pki && docker compose down

docker run --rm -v step_ca_data:/home/step -v ~/nc-import:/import:ro alpine:3.22 sh -c '
  cp /import/intermediate_ca_nc.crt /home/step/certs/intermediate_ca.crt &&
  cp /import/intermediate_ca_nc.key /home/step/secrets/intermediate_ca_key &&
  chown 1000:1000 /home/step/certs/intermediate_ca.crt /home/step/secrets/intermediate_ca_key &&
  chmod 600 /home/step/secrets/intermediate_ca_key'

docker run --rm -it -v step_ca_data:/home/step alpine:3.22 sh -c '
  read -rs -p "Neue Passphrase: " P; echo;
  printf "%s" "$P" > /home/step/secrets/password &&
  chown 1000:1000 /home/step/secrets/password && chmod 600 /home/step/secrets/password'

docker compose up -d && docker compose logs --tail=50 step-ca
```

`ca.json` bleibt unverändert. Danach [[#Prüfen]] und [[#Testzertifikate]].

### 4. Aufräumen

- `~/nc-import` mit `shred -u` leeren und löschen.
- Alle Kopien des **alten** Intermediate-Schlüssels vernichten (Offline-Rechner, alte Backups). Linux `shred -u`, Windows `sdelete`. Auf SSDs ist sicheres Löschen nicht garantiert, entscheidend ist verschlüsselter Speicher.
- Neue CA-Kopie (Schicht 2) anlegen.

## Notfall: Intermediate kompromittiert

Ein Intermediate lässt sich nicht sperren. Die Name Constraints begrenzen den Schaden auf `internal.alkitronic.com` und `alkitronic.local`.

1. step-ca stoppen.
2. Entscheiden: nur Intermediate neu ausstellen (siehe oben) oder, bei Zweifel an der Root, **neue Root** und neues Intermediate.
3. Bei neuer Root: alte Root aus der GPO „PKI – Alkitronic Root CA“ entfernen, neue importieren, Caddy (`/opt/pki/root_ca.crt`) und andere Truststores anpassen.
4. Ursache klären (Zugriff auf `docker01`, Backups).
