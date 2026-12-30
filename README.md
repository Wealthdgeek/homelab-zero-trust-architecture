# Homelab Zero-Trust Infrastructure (`tree`)

A self-hosted Ubuntu Server infrastructure built to practice **Linux System Administration**, **Network Segmentation**, and **Defensive Hardening** in a realistic multi-service environment.

---

## 🏗️ Network & Security Architecture

Instead of exposing dozens of container ports directly to the local network, every internal service is bound strictly to `127.0.0.1` (localhost) and fronted by **Pi-hole** (local DNS) and **Caddy** (internal TLS reverse proxy). Intentionally vulnerable practice targets remain stopped by default and are accessed solely via encrypted SSH local port forwarding (`ssh -L`).

```text
                       [ Home LAN / Tailscale VPN ]
                                    │
                   ┌────────────────┴────────────────┐
                   ▼                                 ▼
         [ Pi-hole DNS (:53) ]              [ UFW Firewall ]
      Resolves *.home -> .127           Default Deny Incoming
                   │                                 │
                   └────────────────┬────────────────┘
                                    ▼
                     [ Caddy Reverse Proxy (Host) ]
                    Terminates Internal TLS (*.home)
                                    │
        ┌───────────────────────────┼───────────────────────────┐
        ▼ (127.0.0.1 Only)          ▼ (127.0.0.1 Only)          ▼ (Isolated Bridge)
┌───────────────────────┐   ┌───────────────────────┐   ┌───────────────────────────┐
│   Core Infrastructure │   │  Vulnerable Targets   │   │  Incus NAT (10.247.237/24)│
│                       │   │  (Stopped by Default) │   │                           │
│ • Vaultwarden (:8222) │   │ • OWASP Juice Shop    │   │ • rocky-lab (.202)        │
│ • Nextcloud   (:8088) │   │   (127.0.0.1:3000)    │   │   Nginx + firewalld IP    │
│ • Uptime Kuma (:3001) │   │ • DVWA                │   │   Rich Rule Lock          │
│ • Syncthing   (:8384) │   │   (127.0.0.1:8081)    │   │ • debian-lab (.249)       │
│ • Jellyfin    (:8096) │   │   *Accessed via ssh -L│   │   Recon & Scanner Node    │
└───────────────────────┘   └───────────────────────┘   └───────────────────────────┘


🛡️ Security & Hardening Controls Implemented

1. Localhost Service Binding (127.0.0.1): All web-facing Docker services bind exclusively to 127.0.0.1:<port> so they cannot be reached directly by bypassing the reverse proxy.
2. Split-Horizon Local DNS & TLS: Pi-hole resolves custom *.home domains internally while Caddy provides automatic internal HTTPS (tls internal) without exposing ports 80/443 to the public internet.
3. Host & Container Firewalling:
	• Host (tree): Protected with ufw restricting inbound LAN/Tailscale traffic to authorized services.
	• Incus Targets (rocky-lab): Enforced zero-trust access using firewalld Rich Rules to accept HTTP (80/tcp) exclusively from the authorized lab node (10.247.237.249).
4. Remote Access & Practice Isolation:
	• Remote administration secured over Tailscale (tailscale0).
	• Vulnerable web apps (OWASP Juice Shop, DVWA) remain powered off when idle, are omitted from DNS/reverse-proxy routing, and are accessed strictly through SSH tunnels (ssh -L 3000:127.0.0.1:3000 user@192.168.0.127).
5. Automated Backups & Health Monitoring:
	• Nightly automated configuration backups scheduled at 03:00 via backup-configs.sh.
	• Service uptime monitored continuously via Uptime Kuma (status.home) alongside a custom CLI health check alias (checktree).

📂 Repository Contents

• scripts/ – Sanitized system health-check (checktree.sh) and automated backup scripts.
• configs/ – Sanitized Caddyfile reverse-proxy routing and systemd FUSE mount unit templates.
• docs/ – Real-world troubleshooting logs (diagnosing firewalld blocks, Docker rshared FUSE mount propagation, and port collisions).
