---
title: Caddy Reverse Proxy
datum: 2026-11-05
autor: Kaylee Sachs (IT)
status: In Betrieb – pgAdmin läuft über Caddy
tags: [it-security, caddy, reverse-proxy, tls, docker, pki]
---

# Caddy als Reverse Proxy auf docker01

> [!summary] Kernaussage
> **Caddy** nimmt auf `docker01` alle HTTPS-Anfragen an (Port 443) und leitet sie an die internen Docker-Dienste weiter. Die Zertifikate holt Caddy automatisch per ACME von der internen CA ([[PKI step-ca]]).
> Die Dienste selbst veröffentlichen danach **keine eigenen Ports** mehr, sie sind nur noch über Caddy erreichbar.
> Erster Dienst: **pgAdmin** (`pgadmin.internal.alkitronic.com`), bisher per HTTP-Port direkt erreichbar.

## Aufbau

```text
Client (vertraut der Root per GPO)
   |  https://pgadmin.internal.alkitronic.com
   v
docker01:443  Caddy  ──(Docker-Netz "proxy")──>  pgadmin:5050
   |
   |  ACME (Zertifikat holen/erneuern, 24 h Laufzeit)
   v
step-ca  (im Netz "proxy" unter dem Alias pki.internal.alkitronic.com)
```

- Gemeinsames Docker-Netz `proxy` für Caddy, step-ca und alle Dienste hinter Caddy.
- step-ca bekommt im Netz `proxy` den Alias `pki.internal.alkitronic.com`. Caddy erreicht die CA damit direkt im Docker-Netz. Später kann Port 9000 nach außen eingeschränkt werden.
- Die Namensprüfung (http-01) läuft von step-ca über DNS → `docker01:80` → Caddy.
- Benennung: Dienste immer genau eine Ebene unter `internal.alkitronic.com` (Vorgabe der CA-Policy).

## Einrichtung

### 0. Vorbereitung

```bash
ss -ltnp | grep -E ':(80|443) '        # Ports 80/443 müssen frei sein
docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Ports}}'
docker inspect <pgadmin-container> --format '{{ index .Config.Labels "com.docker.compose.project.working_dir" }}'
```

DNS (Admin-Konto): A-Record `pgadmin.internal.alkitronic.com` → IP von `docker01`.

### 1. Gemeinsames Netz

```bash
docker network create proxy
```

### 2. step-ca ins Netz `proxy` hängen

Ergänzung in `/opt/pki/compose.yaml`:

```yaml
services:
  step-ca:
    # ... bisherige Einstellungen unverändert ...
    networks:
      default:
      proxy:
        aliases:
          - pki.internal.alkitronic.com

networks:
  proxy:
    external: true
```

```bash
cd /opt/pki && docker compose up -d && docker compose ps
```

### 3. Caddy

Verzeichnis `/opt/proxy`.

`compose.yaml`:

```yaml
services:
  caddy:
    image: caddy:2.11.1
    container_name: caddy
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./Caddyfile:/etc/caddy/Caddyfile:ro
      - /opt/pki/root_ca.crt:/etc/caddy/root_ca.crt:ro
      - caddy_data:/data
      - caddy_config:/config
    networks:
      - proxy

volumes:
  caddy_data:
  caddy_config:

networks:
  proxy:
    external: true
```

`Caddyfile`:

```
{
	acme_ca https://pki.internal.alkitronic.com:9000/acme/acme/directory
	acme_ca_root /etc/caddy/root_ca.crt
	ocsp_stapling off
}

pgadmin.internal.alkitronic.com {
	reverse_proxy pgadmin:5050
}
```

`ocsp_stapling off`: step-ca hat keinen OCSP-Dienst, ohne die Option warnt Caddy bei jedem Zertifikat „stapling OCSP“.

```bash
cd /opt/proxy && docker compose up -d
docker compose logs -f caddy      # warten auf "certificate obtained successfully"
```

- `caddy_data` enthält die privaten Schlüssel der Dienstzertifikate.
- Image-Version festgelegt wie bei step-ca. Updates bewusst einspielen.

### 4. pgAdmin hinter Caddy

Erst testen, solange der alte Port noch offen ist. Dafür pgAdmin ins Netz `proxy` hängen (Compose-Datei von pgAdmin):

```yaml
services:
  pgadmin:
    # ...
    networks:
      - proxy

networks:
  proxy:
    external: true
```

**Wichtig:** `proxy` muss auch hier unter `networks:` als `external: true` stehen. Sonst legt Compose ein eigenes Netz `<projekt>_proxy` an, und Caddy erreicht den Dienst nicht (so passiert bei pgAdmin).

Falls die Compose-Datei bisher kein `networks` hat, zusätzlich `default` eintragen, wenn pgAdmin mit anderen Containern im selben Projekt sprechen muss (z. B. einer Datenbank).

### 5. Test

- Im Browser `https://pgadmin.internal.alkitronic.com`: keine Warnung, Kette Root → Infrastructure CA → pgadmin.
- Im Zertifikat: erweiterte Schlüsselverwendung nur „Serverauthentifizierung“.
- `http://pgadmin.internal.alkitronic.com` leitet auf HTTPS um.
- Nach ca. 16 h prüfen, ob Caddy das Zertifikat erneuert hat (Log: „certificate obtained successfully“, neues Ablaufdatum).

### 6. Alten Port schließen

In der Compose-Datei von pgAdmin den Abschnitt `ports:` entfernen, `docker compose up -d`. Danach ist pgAdmin nur noch über Caddy erreichbar. Lesezeichen/Verknüpfungen der Nutzer auf die neue Adresse umstellen.

## Feste IP für Caddy (für X-Forwarded-For)

*Umgesetzt 2026-11-06.* Dienste hinter Caddy, die `X-Forwarded-For` auswerten, sollen **nur Caddy** als Proxy vertrauen, nicht dem ganzen Netz `proxy`. Sonst könnte jeder Container im Netz (pgAdmin, step-ca, …) falsche Client-IPs vortäuschen.

- Feste IPs gehen in Docker nur in Netzen mit **selbst festgelegtem Subnetz**. Das Netz `proxy` wurde ohne Subnetz angelegt und muss neu erstellt werden.
- `--ip-range` begrenzt die automatische Vergabe auf die obere Hälfte. Die feste IP von Caddy kann so nie doppelt vergeben werden.
- Bisher automatisch vergeben: `172.20.0.0/16`. Geplant: verkleinert auf `172.20.0.0/24` (weniger Überschneidungsrisiko mit Firmennetz/VPN), Caddy fest auf `172.20.0.10`, automatische Vergabe ab `172.20.0.128`.
- Vor dem Umbau prüfen, welche Container im Netz hängen, und alle zugehörigen Compose-Projekte stoppen.
- Caddy ignoriert von Clients mitgeschickte `X-Forwarded-*`-Header standardmäßig (keine `trusted_proxies` gesetzt) und setzt eigene. Das passt.

```bash
docker network inspect proxy --format '{{json .IPAM.Config}}'   # bisheriges Subnetz

# alle Projekte im Netz stoppen (Volumes bleiben erhalten)
cd /opt/proxy && docker compose down
cd /opt/postgres && docker compose down
cd /opt/pki && docker compose down

docker network rm proxy
docker network create --subnet 172.20.0.0/24 --ip-range 172.20.0.128/25 proxy

cd /opt/pki && docker compose up -d
cd /opt/postgres && docker compose up -d
cd /opt/proxy && docker compose up -d
```

In `/opt/proxy/compose.yaml`:

```yaml
    networks:
      proxy:
        ipv4_address: 172.20.0.10
```

Im Dienst dann nur `172.20.0.10` als vertrauenswürdigen Proxy eintragen.

### pgAdmin hinter Caddy

pgAdmin vertraut Proxys nicht nach IP, sondern nach **Anzahl der Stufen** (Werkzeug ProxyFix). Standard laut Doku: `PROXY_X_FOR_COUNT = 1`, `PROXY_X_PROTO_COUNT = 0`, `PROXY_X_HOST_COUNT = 0`, `PROXY_X_PORT_COUNT = 1`, `PROXY_X_PREFIX_COUNT = 0`. Für eine Proxystufe passt das bereits.

- Das Stufenmodell vertraut dem, der direkt verbindet. Deshalb muss pgAdmin **ohne eigenen Port** bleiben, sonst könnte jeder im Netz eine Client-IP vortäuschen.
- Optional, damit pgAdmin weiß, dass außen HTTPS läuft: `PGADMIN_CONFIG_PROXY_X_PROTO_COUNT: 1` in `/opt/postgres/compose.yaml` (Umgebungsvariablen mit Präfix `PGADMIN_CONFIG_` überschreiben `config.py`).

## Stand docker01 (2026-11-06)

| Projekt | Compose-Datei | Container |
|---|---|---|
| PKI | `/opt/pki/compose.yaml` | `step-ca` |
| Proxy | `/opt/proxy/compose.yaml` | `caddy` |
| Postgres | `/opt/postgres/compose.yaml` | `postgres` (18), `pgadmin` (`dpage/pgadmin4:9.19`, lauscht intern auf **5050**) |

Der direkte Port von pgAdmin (5050) ist bereits entfernt. pgAdmin wird noch nicht genutzt.

## Offene Punkte

- [x] DNS-Record `pgadmin.internal.alkitronic.com`
- [x] Netz `proxy`, step-ca mit Alias
- [x] Caddy aufsetzen, erstes Zertifikat (2026-11-06)
  - Zertifikat geprüft: ECDSA P-256, 24 h, nur `serverAuth`, SAN `pgadmin.internal.alkitronic.com` (kritisch, Subject leer, wie von Caddy angefordert), Provisioner `acme`. Netz `proxy` sauber, kein Rest-Netz.
- [x] pgAdmin umziehen, alter Port geschlossen (2026-11-06)
- [ ] Erneuerung nach ca. 16 h prüfen
- [ ] n8n und weitere Dienste umziehen
- [ ] Port 9000 von step-ca nach außen einschränken (nur Admins)
- [ ] Caddy ins Monitoring
- [ ] IST-Stand in alkiINFRA nachtragen
