---
title: Caddy Reverse Proxy
datum: 2026-11-06
autor: Kaylee Sachs (IT)
status: In Betrieb
tags: [it-security, caddy, reverse-proxy, tls, docker, pki]
---

# Caddy als Reverse Proxy auf docker01

> [!summary] Kernaussage
> **Caddy** nimmt auf `docker01` alle HTTPS-Anfragen an (Port 443) und leitet sie an die internen Docker-Dienste weiter. Die Zertifikate holt Caddy automatisch per ACME von der internen CA ([[PKI step-ca]]).
> Die Dienste veröffentlichen **keine eigenen Ports**, sie sind nur über Caddy erreichbar.
> Dienste hinter Caddy: **pgAdmin** (`pgadmin.internal.alkitronic.com`), **n8n** (`n8n.internal.alkitronic.com`), **Activepieces** (`activepieces.internal.alkitronic.com`).

## Aufbau

```text
Client (vertraut der Root per GPO)
   |  https://pgadmin.internal.alkitronic.com
   v
docker01:443  Caddy (172.20.0.10)  ──(Docker-Netz "proxy")──>  pgadmin:5050
   |
   |  ACME (Zertifikate holen/erneuern, 24 h Laufzeit)
   v
step-ca  (im Netz "proxy" unter dem Alias pki.internal.alkitronic.com)
```

- Gemeinsames Docker-Netz `proxy` für Caddy, step-ca und alle Dienste hinter Caddy.
- Caddy erreicht die CA über den Alias `pki.internal.alkitronic.com` direkt im Docker-Netz.
- Die Namensprüfung (http-01) läuft von step-ca über DNS → `docker01:80` → Caddy.
- HTTP (Port 80) leitet automatisch auf HTTPS um.
- Benennung: Dienste immer genau eine Ebene unter `internal.alkitronic.com` (Vorgabe der CA-Policy).

## Komponenten auf docker01

| Projekt | Compose-Datei | Container |
|---|---|---|
| PKI | `/opt/pki/compose.yaml` | `step-ca` |
| Proxy | `/opt/proxy/compose.yaml`, `/opt/proxy/Caddyfile` | `caddy` (`caddy:2.11.1`) |
| Postgres | `/opt/postgres/compose.yaml` | `postgres` (18), `pgadmin` (`dpage/pgadmin4:9.19`, lauscht intern auf 5050) |
| alkiINFRA | `/opt/alkiinfra/deploy/compose.yaml`, `deploy/.env` | `alkiinfra` (lauscht intern auf 3000) |
| n8n | `/opt/n8n/compose.yaml`, `.env` | `n8n` (lauscht intern auf 5678, Datenbank auf `postgres`) |
| Activepieces | `/opt/activepieces/compose.yaml`, `.env` | `activepieces` (lauscht intern auf 80, Datenbank auf `postgres`), eigener Dienst `redis` |

- `docker01` läuft mit Ubuntu Server 26.04.1 LTS.
- Im Netz `proxy` hängen `caddy`, `step-ca`, `pgadmin`, `alkiinfra`, `n8n` und `activepieces`. `postgres` hängt **nicht** darin.
- Ein zweites gemeinsames Netz `postgres` (ohne feste IP-Bereiche) verbindet `postgres`, `pgadmin`, `alkiinfra`, `n8n` und `activepieces`.
- Das Volume `caddy_data` enthält die privaten Schlüssel der Dienstzertifikate.
- Die Image-Version von Caddy ist festgelegt, Updates werden bewusst eingespielt.

## Netz `proxy`

| Einstellung | Wert |
|---|---|
| Subnetz | `172.20.0.0/24` |
| Automatische Vergabe | `172.20.0.128/25` |
| Caddy (fest) | `172.20.0.10` |
| Alias step-ca | `pki.internal.alkitronic.com` |

Die feste IP liegt außerhalb der automatischen Vergabe und kann nicht doppelt vergeben werden. Dienste, die `X-Forwarded-*`-Header auswerten, vertrauen **nur** `172.20.0.10`, nicht dem ganzen Netz. Sonst könnte jeder Container im Netz falsche Client-IPs vortäuschen.

## Konfiguration

`/opt/proxy/compose.yaml`:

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
      proxy:
        ipv4_address: 172.20.0.10

volumes:
  caddy_data:
  caddy_config:

networks:
  proxy:
    external: true
```

`/opt/proxy/Caddyfile`:

```
{
	acme_ca https://pki.internal.alkitronic.com:9000/acme/acme/directory
	acme_ca_root /etc/caddy/root_ca.crt
	ocsp_stapling off
}

pgadmin.internal.alkitronic.com {
	reverse_proxy pgadmin:5050
}

n8n.internal.alkitronic.com {
	reverse_proxy n8n:5678
}

activepieces.internal.alkitronic.com {
	reverse_proxy activepieces:80
}
```

- `acme_ca_root`: Caddy vertraut der internen Root für die Verbindung zur CA.
- `ocsp_stapling off`: step-ca hat keinen OCSP-Dienst. Ohne die Option warnt Caddy bei jedem Zertifikat „stapling OCSP“.
- Von Clients mitgeschickte `X-Forwarded-*`-Header ignoriert Caddy (keine `trusted_proxies` gesetzt) und setzt eigene.

Netzanteil in `/opt/pki/compose.yaml`:

```yaml
services:
  step-ca:
    # ...
    networks:
      default:
      proxy:
        aliases:
          - pki.internal.alkitronic.com

networks:
  proxy:
    external: true
```

Netzanteil in `/opt/postgres/compose.yaml` (pgAdmin, ohne `ports:`):

```yaml
services:
  pgadmin:
    # ...
    networks:
      - default
      - proxy

networks:
  proxy:
    external: true
```

## pgAdmin

pgAdmin vertraut Proxys nach **Anzahl der Stufen**, nicht nach IP. Die Standardwerte (`PROXY_X_FOR_COUNT = 1`, `PROXY_X_PROTO_COUNT = 0`, `PROXY_X_HOST_COUNT = 0`, `PROXY_X_PORT_COUNT = 1`, `PROXY_X_PREFIX_COUNT = 0`) passen für eine Proxystufe.

- Das Stufenmodell vertraut dem, der direkt verbindet. pgAdmin darf deshalb **keinen eigenen Port** veröffentlichen.
- Optional: `PGADMIN_CONFIG_PROXY_X_PROTO_COUNT: 1` unter `environment`, damit pgAdmin weiß, dass außen HTTPS läuft.

## Neuen Dienst hinter Caddy stellen

1. DNS (Admin-Konto): A-Record `<dienst>.internal.alkitronic.com` → IP von `docker01`.
2. Dienst ins Netz `proxy` hängen, **mit `external: true`**. Ohne diese Angabe legt Compose ein eigenes Netz `<projekt>_proxy` an, und Caddy erreicht den Dienst nicht. `default` zusätzlich eintragen, wenn der Dienst mit anderen Containern im eigenen Projekt spricht.
3. Im Caddyfile einen Block ergänzen:
   ```
   <dienst>.internal.alkitronic.com {
   	reverse_proxy <container>:<interner-port>
   }
   ```
4. `cd /opt/proxy && docker compose restart caddy`, im Log auf „certificate obtained successfully“ achten.
5. Testen (siehe unten), danach den `ports:`-Eintrag des Dienstes entfernen.
6. Wertet der Dienst `X-Forwarded-*` aus: nur `172.20.0.10` als Proxy vertrauen bzw. eine Proxystufe.

## Prüfen

```bash
cd /opt/proxy && docker compose logs caddy | grep -iE "obtained|error"
docker network inspect proxy --format '{{range .Containers}}{{.Name}} {{.IPv4Address}}{{println}}{{end}}'
```

- Im Browser: keine Warnung, Kette Root → Alkitronic Infrastructure CA → Dienst.
- Dienstzertifikate: ECDSA P-256, 24 h Laufzeit, Schlüsselverwendung nur „Serverauthentifizierung“ (ACME-Vorlage der CA), Name im SAN (kritisch), Subject leer.
- Caddy erneuert nach ca. 16 h selbstständig (neues „Not Before“/„Not After“).

## Netz `proxy` neu anlegen

Nur nötig, falls das Netz verloren geht oder geändert werden muss. Erst alle Projekte im Netz stoppen (Volumes bleiben erhalten):

```bash
for c in $(docker network inspect proxy --format '{{range .Containers}}{{.Name}} {{end}}'); do
  echo "$c -> $(docker inspect $c --format '{{ index .Config.Labels "com.docker.compose.project.working_dir" }}')"
done

cd /opt/proxy && docker compose down
cd /opt/postgres && docker compose down
cd /opt/alkiinfra && docker compose -f deploy/compose.yaml down
cd /opt/n8n && docker compose down
cd /opt/pki && docker compose down

docker network rm proxy
docker network create --subnet 172.20.0.0/24 --ip-range 172.20.0.128/25 proxy

cd /opt/pki && docker compose up -d
cd /opt/postgres && docker compose up -d
cd /opt/alkiinfra && docker compose -f deploy/compose.yaml up -d
cd /opt/n8n && docker compose up -d
cd /opt/proxy && docker compose up -d
```

## Offene Punkte

- [x] Automatische Erneuerung des pgAdmin-Zertifikats bestätigt (2026-11-23: aktuelles Zertifikat gültig 2026-11-23 00:03 bis 2026-11-24 00:04 UTC, Aussteller Alkitronic Infrastructure CA)
- [x] n8n hinter Caddy stellen (2026-11-09, `N8N_PROXY_HOPS=1`, kein eigener Port)
- [x] Activepieces hinter Caddy stellen (2026-11-09, kein eigener Port)
- [ ] Port 9000 von step-ca nach außen einschränken (nur Admins)
- [ ] Caddy ins [[Monitoring]]
