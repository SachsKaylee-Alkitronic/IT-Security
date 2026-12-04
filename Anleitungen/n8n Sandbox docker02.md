---
title: n8n Sandbox auf docker02
datum: 2026-12-04
autor: Kaylee Sachs (IT), Entwurf mit Claude
status: Plan – noch nicht umgesetzt
tags: [it-security, n8n, docker, sandbox, anleitung]
---

# n8n Sandbox auf docker02

> [!summary] Kernaussage
> Der n8n-Assistant führt Code in einer Sandbox aus. Dafür läuft der **n8n Sandbox Service** auf einer **eigenen VM `docker02`**, nicht auf `docker01`. n8n auf `docker01` spricht ihn über `http://docker02.internal.alkitronic.com:8080` an. Grund: Der Runner ist privilegiertes Docker-in-Docker, laut n8n gleichbedeutend mit root auf dem Host. `docker01` hält aber step-ca, die Schlüssel der Caddy-Zertifikate und Postgres. Passt zu Punkt 1 („Isolieren“) der Checkliste in [[n8n]].

## Aufbau

| Wo | Was |
|---|---|
| `docker01` | n8n (unverändert), bekommt nur neue Umgebungsvariablen |
| `docker02` | `sandbox-certs` (einmalig, erzeugt mTLS-Zertifikate), `sandbox-api` (Port 8080, vom LAN erreichbar), `sandbox-runner-1` (privilegiert, nur intern) |

Es gibt keine Daten, die gesichert werden müssten. Die VM lässt sich aus dieser Anleitung neu aufbauen, die Secrets liegen im Passwortmanager.

## 1. VM anlegen
- Hyper-V, Generation 2, Ubuntu Server wie `docker01`, Netz „Virtueller Switch“, untagged
- Startwerte (Schätzung, nicht getestet): 4 vCPU, 8 GB RAM fest, 60 GB Platte. Die n8n-Doku nennt für Kubernetes-Knoten mindestens 4 CPUs und 4 GB RAM.
- Startaktion wie `DOCKER01` (`StartIfRunning`, Stoppaktion `ShutDown`)
- Feste IP bzw. DHCP-Reservierung und DNS-Eintrag `docker02.internal.alkitronic.com`
- [ ] Nach der Umsetzung in alkiINFRA anlegen (Gerät und App)

## 2. Docker installieren
Docker Engine aus dem offiziellen Docker-Repository (Anleitung auf docs.docker.com/engine/install/ubuntu). Vorher prüfen, ob die verwendete Ubuntu-Version dort unterstützt wird.

## 3. Stack anlegen
```bash
sudo mkdir -p /opt/n8n-sandbox && cd /opt/n8n-sandbox
# compose.yaml aus dem Vault hochladen (Anleitungen/n8n-sandbox-docker02/compose.yaml)
```

`.env` mit drei zufälligen Secrets erzeugen. Die Sandbox-Version zuvor in `docker/get-n8n.sh` im n8n-Repository prüfen (Variable `SANDBOX_VERSION`, dort am 2026-12-04: `1.8.1`). `<IP von docker02>` ersetzen.
```bash
sudo bash -c '
umask 077
API_KEY=$(openssl rand -hex 24); RUNNER_KEY=$(openssl rand -hex 24); REG=$(openssl rand -hex 24)
cat > /opt/n8n-sandbox/.env <<EOF
N8N_SANDBOX_VERSION=1.8.1
SANDBOX_BIND_IP=<IP von docker02>
SANDBOX_API_KEYS=$API_KEY
SANDBOX_API_RUNNER_REGISTRATION_TOKEN=$REG
SANDBOX_RUNNER_REGISTRATION_TOKEN=$REG
SANDBOX_API_RUNNER_API_KEY=$RUNNER_KEY
SANDBOX_RUNNER_API_KEYS=$RUNNER_KEY
EOF
echo "N8N_SANDBOX_SERVICE_API_KEY=$API_KEY"
'
```
Die ausgegebene Zeile (der API-Key für n8n) **im Passwortmanager ablegen**. Die Paare `SANDBOX_API_*` und `SANDBOX_RUNNER_*` müssen jeweils gleich sein, sonst registriert sich der Runner nicht.

## 4. Firewall
Veröffentlichte Docker-Ports umgehen `ufw`. Der Zugriff auf 8080 wird deshalb in der Kette `DOCKER-USER` auf `docker01` (192.168.0.50) beschränkt. Schnittstellenname (`eth0`) bei Bedarf anpassen:
```bash
sudo iptables -I DOCKER-USER -i eth0 -p tcp --dport 8080 ! -s 192.168.0.50 -j DROP
sudo apt install iptables-persistent   # speichert die Regel über Neustarts
```
- [ ] Regel testen (von einem anderen Rechner muss 8080 geblockt sein) und nach einem Neustart erneut prüfen. Nicht getestet.

## 5. Starten und prüfen
```bash
cd /opt/n8n-sandbox
docker compose up -d
docker compose ps                                  # sandbox-api: healthy
docker compose logs sandbox-api | grep -i runner   # Runner hat sich registriert
curl http://localhost:8080/healthz                 # {"status":"ok"}
```
Von `docker01` aus: `curl http://docker02.internal.alkitronic.com:8080/healthz`. Der Runner lädt das Sandbox-Image beim ersten Einsatz aus `ghcr.io` nach, `docker02` braucht dafür ausgehend Internet.

## 6. n8n auf docker01 anbinden
In `/opt/n8n/compose.yaml` unter `environment` (wie die anderen Einstellungen):
```yaml
      N8N_INSTANCE_AI_SANDBOX_ENABLED: "true"
      N8N_INSTANCE_AI_SANDBOX_PROVIDER: n8n-sandbox
      N8N_INSTANCE_AI_SANDBOX_API_URL: http://docker02.internal.alkitronic.com:8080
      N8N_SANDBOX_SERVICE_URL: http://docker02.internal.alkitronic.com:8080
      N8N_SANDBOX_SERVICE_API_KEY: ${N8N_SANDBOX_SERVICE_API_KEY}
```
In `/opt/n8n/.env` die Zeile `N8N_SANDBOX_SERVICE_API_KEY=…` aus Schritt 3 eintragen. Danach `docker compose up -d n8n`.

Alternativ lassen sich URL und Key im Dialog „Add a code sandbox“ eintragen. Ob der Dialog bei gesetzten Variablen übersprungen wird oder die Werte selbst speichert, ist nicht geprüft.

## Betrieb
- **Updates:** `N8N_SANDBOX_VERSION` in `.env` anheben, dann `docker compose pull && docker compose up -d`. API, Runner und Sandbox-Image immer gemeinsam (eine Variable).
- **Zertifikate:** Die mTLS-Zertifikate im Volume `sandbox-tls` erneuern sich laut n8n-Doku nicht automatisch.
  - [ ] Ablaufdatum ermitteln und Erneuerung einplanen
- **Monitoring:** `/healthz` auf Port 8080 ins [[Monitoring]] aufnehmen.
- **Ports:** Außer 8080 von `sandbox-api` nichts veröffentlichen und nichts anderes auf `docker02` betreiben.

## Offene Punkte
- [ ] Prüfen, ob Code in der Sandbox ausgehend ins interne Netz kommt. Falls ja, ausgehenden Verkehr von `docker02` auf das Nötige beschränken (DNS, `ghcr.io`, benötigte Ziele).
- [ ] Optional: TLS für die Strecke n8n → Sandbox-API über einen Caddy auf `docker02` mit Zertifikat von [[PKI step-ca|step-ca]]. Nicht getestet, ob `sandbox-api` hinter einem Reverse Proxy funktioniert. Bis dahin läuft der API-Key unverschlüsselt im LAN.
- [ ] Web-Suche des Assistants (SearXNG oder Brave-API-Key) ist nicht Teil dieser Anleitung.

## Quellen
- [Set up n8n Assistant](https://docs.n8n.io/deploy/host-n8n/configure-n8n/set-up-n8n-assistant)
- [Install using Docker Compose](https://docs.n8n.io/deploy/host-n8n/install-options/install-using-docker-compose)
- `docker/get-n8n-compose.yml` und `docker/get-n8n.sh` im n8n-Repository (Stand 2026-12-04)
