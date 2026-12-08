<p align="center"><img src="docs/images/logo.png" width="96" alt=""></p>

<h1 align="center">Jacquard · home-server edition</h1>

<p align="center"><b>Your self-hosted AI agent harness, always on, on your NAS or home server.</b><br>
Reachable from your phone, wired to the services you already self-host (photos, documents, media), backed up with the rest of your NAS.</p>

<p align="center">
<img alt="License: AGPL-3.0" src="https://img.shields.io/badge/license-AGPL--3.0-blue">
<img alt="Version" src="https://img.shields.io/badge/version-1.1.0-5b53d6">
<img alt="Docker" src="https://img.shields.io/badge/Docker-Compose%20v2-2496ed">
<img alt="Runs on" src="https://img.shields.io/badge/runs%20on-NAS%20%C2%B7%20mini%20PC%20%C2%B7%20Linux-2ea44f">
<img alt="No API key" src="https://img.shields.io/badge/API%20key-not%20needed-orange">
<img alt="Status" src="https://img.shields.io/badge/status-alpha-lightgrey">
</p>
<p align="center"><b>English</b> · <a href="README.fr.md">Français</a></p>

> **Two editions, one code base.**
> - **Home-server edition** (this repository): Docker on a NAS, a mini PC or any Linux box. Always on, phone access, self-hosted services.
> - **Single-PC edition**: [**jacquard**](https://github.com/SHuttooo/jacquard), one desktop app for Windows or Linux, nothing else to run. It is also the **core**: all the code lives there.
>
> This repository holds no copy of the code. It pins a tested version of the core ([`CORE_VERSION`](CORE_VERSION)) and adds what only a server needs.

**New to Jacquard?** The [guide](https://github.com/SHuttooo/jacquard/blob/main/docs/guide.md) explains what it does, which edition to pick and how to use it.

**Installing with an AI assistant?** Give it this repository and ask it to follow [AGENTS.md](AGENTS.md). Doing it yourself? The steps are below.

| | **[Jacquard](https://github.com/SHuttooo/jacquard)** | **Jacquard Server** (this repository) |
|---|---|---|
| Runs on | your Windows or Linux PC | Docker on a NAS, mini PC or Linux box |
| Install | one installer | `./install.sh` |
| Available | while your computer is on | always, also from your phone |
| Extras | | sandbox for agent code, self-hosted services, Docker lab |

<p align="center"><img src="docs/images/telephone.png" width="24%" alt="Jacquard on a phone"></p>

## What this edition adds to the core

| | |
|---|---|
| **One-command install** | `./install.sh` downloads the pinned core, prepares folders, tokens and settings, asks for your admin account, builds and starts. Safe to re-run. |
| **Self-hosted services** | Jacquard agents can search and act on Immich, Paperless-ngx, Jellyfin, Jellyseerr, Radarr, Sonarr, Prowlarr, Bazarr, qBittorrent, Audiobookshelf and n8n, with keys kept in a secret file outside every repository. [docs/services.md](docs/services.md) |
| **Docker lab** | Agents may start throwaway `jacquard-lab-*` containers to try things, through a guardian and a restricted socket proxy, never the Docker socket itself, and only with your approval. |
| **NAS guides** | UGREEN, Synology, TrueNAS SCALE, Unraid, Proxmox / Debian: paths, users, starting at boot. [docs/nas.md](docs/nas.md) |
| **Pinned, reproducible updates** | Each release of this edition names one exact core commit. `git pull && ./update.sh` moves to it and keeps your data. |

## Install

You need Docker with Compose v2, git, 4 GB of free memory, and one engine: a Claude (Claude Code), ChatGPT (Codex) or Google AI (Antigravity) subscription, or local models (LM Studio, Ollama).

```bash
git clone https://github.com/SHuttooo/jacquard-server.git jacquard-server && cd jacquard-server
./install.sh                     # first run creates homelab.env: edit it (data folder, services), then run again
docker exec -it jacquard claude    # sign in to your subscription once (or: codex login --device-auth, agy)
```

Open `http://127.0.0.1:7777` on the server, or set up phone access with Tailscale ([docs/nas.md](docs/nas.md#phone-access)). Jacquard never listens on your network directly.

## Layout

```
jacquard-server/               this repository
├─ CORE_VERSION              core repository + exact commit installed
├─ install.sh  update.sh     install, update (both keep your data)
├─ compose.homelab.yml       server extras layered on the core's compose file
├─ homelab.env               your settings (created by install.sh, never committed)
├─ secrets-services/         service keys, Docker guardian token (600, never committed)
└─ jacquard/                   the core, checked out at CORE_VERSION (never committed)
```

## Update

```bash
git pull && ./update.sh
```

## Security, contributing, license

The guard, the sandbox and the audit log are part of the core: see its [SECURITY.md](https://github.com/SHuttooo/jacquard/blob/main/SECURITY.md). Issues and changes to the code go to the core; issues about installing on a given NAS go here.

Dual-licensed like the core: [AGPL-3.0](LICENSE), with a commercial license available (contact the author through their GitHub profile).
