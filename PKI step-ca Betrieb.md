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

*Vorschlag aus der [[PKI step-ca#Bewertung|Bewertung]], noch nicht umgesetzt.* Auf dem **Offline-Rechner** mit der Root ausführen.

Vorlage `intermediate-nc.tpl`:

```json
{
  "subject": {{ toJson .Subject }},
  "keyUsage": ["certSign", "crlSign"],
  "basicConstraints": { "isCA": true, "maxPathLen": 0 },
  "nameConstraints": {
    "critical": true,
    "permittedDNSDomains": ["internal.alkitronic.com", "alkitronic.local"],
    "permittedIPRanges": ["<internes Netz, z. B. 192.168.x.0/24>"]
  }
}
```

```bash
step certificate create "Alkitronic Infrastructure CA" \
  intermediate_ca.crt intermediate_ca.key \
  --template intermediate-nc.tpl \
  --ca root_ca.crt --ca-key root_ca.key \
  --not-after <Laufzeit, z. B. 43800h = 5 Jahre>
```

Danach: neues Zertifikat und neuen Schlüssel ins Volume, Passwortdatei anpassen, Neustart, Health/ACME prüfen, Testzertifikat für einen erlaubten **und** einen nicht erlaubten Namen ausstellen (muss scheitern bzw. vom Client abgelehnt werden).

## Policy in step-ca

*Vorschlag, noch nicht umgesetzt.* Zusätzlich zu den Name Constraints, je Provisioner in `ca.json`:

```json
{
  "type": "ACME",
  "name": "acme",
  "policy": {
    "x509": {
      "allow": { "dns": ["*.internal.alkitronic.com"] },
      "allowWildcardNames": false
    }
  }
}
```

Für den JWK-Provisioner ggf. zusätzlich `*.alkitronic.local` (RDP). Die Policy wirkt nur, solange step-ca nicht umgangen wird. Bei gestohlenem Schlüssel schützen nur die Name Constraints.
