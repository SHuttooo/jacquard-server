# AGENTS.md: notes for AI assistants

This file is written for AI assistants (Claude Code, Codex, Gemini, Cursor…). A person may give you this repository and ask you to **install Jacquard on their NAS or home server**. Humans: the same steps, for people, are in [README.md](README.md) and [docs/nas.md](docs/nas.md).

This repository holds no application code. `install.sh` clones the Jacquard core at the commit pinned in `CORE_VERSION` into `./jacquard`, fills the core's settings from `homelab.env`, then runs the core's installer with `compose.homelab.yml` layered on top. For anything about the application itself, read the core's [AGENTS.md](https://github.com/SHuttooo/jacquard/blob/main/AGENTS.md).

## Ground rules

- **Ask, do not guess**: where the person's files live, which services they run, which subscription to use first, their username.
- **Never type, choose or store a passphrase, a password, an API key of a service or a subscription sign-in for them.** The account step and the sign-in step are interactive: hand the terminal to the person. Service keys go in `secrets-services/services.json`, written by the person or with their explicit go-ahead.
- Never expose Jacquard to the internet. Remote access goes through Tailscale or another private VPN.
- Never delete `homelab.env`, `secrets-services/`, or the core's `data/ comptes/ journal/ secrets/`: they hold the person's settings, keys and data.
- Never give Jacquard the Docker socket. The Docker lab uses its own guardian and proxy; leave that as it is.

## Install

1. **Prerequisites** (stop with a clear message if one is missing):
   ```bash
   docker --version && docker compose version    # Compose v2 required
   git --version                                 # on some NAS: from the package center
   free -g                                       # 4 GB free at least, 6 GB comfortable
   ```
   NAS specifics (where Docker lives, which user, shared folder paths, starting at boot) are in [docs/nas.md](docs/nas.md). Read the section for the person's NAS before going on.
2. **Clone and create the settings file:**
   ```bash
   git clone https://github.com/SHuttooo/jacquard-server.git jacquard-server && cd jacquard-server
   ./install.sh                   # first run: only creates homelab.env, then stops
   ```
3. **Fill `homelab.env`** with the person:

   | Variable | Example | Meaning |
   |---|---|---|
   | `DATA_DIR` | `/volume1/Documents` | the person's files, mounted at `/mnt/donnees` (Synology/UGREEN/QNAP `/volume1/…`, TrueNAS `/mnt/<pool>/…`, Unraid `/mnt/user/…`) |
   | `TZ` | `Europe/Paris` | time zone |
   | `MEMORY` / `CPUS` | `6g` / `2` | container limits |
   | `SERVICES_HOST` | `192.168.1.10` | where Immich, Paperless… publish their ports; empty = off |
   | `DOCKER_LAB_DIR` | `/volume1/docker/jacquard-lab` | folder for throwaway lab containers; empty = off |
   | `BROWSER` / `DICTATION` | `0` | `1` adds a browser for agents / local dictation |

4. **Install.** Interactive: the person types their name, username and passphrase. `JACQUARD_MOTEUR` picks the subscription used first (otherwise the installer asks):
   ```bash
   JACQUARD_MOTEUR=claude ./install.sh              # claude | codex | antigravity | lmstudio
   ```
   To check the settings without building or starting anything: `./install.sh --preparer`.
5. **Sign in to one subscription** (done by the person): `docker exec -it jacquard claude`, or `docker exec -it jacquard codex login --device-auth`, or `docker exec -it jacquard agy`.
6. **Self-hosted services (optional):** follow [docs/services.md](docs/services.md); keys go in `secrets-services/services.json`, then `./install.sh` again.
7. **Verify:**
   ```bash
   curl -fsS http://127.0.0.1:7777/healthz                    # {"ok":true,...}
   docker ps --format '{{.Names}} {{.Status}}' | grep jacquard  # jacquard "(healthy)", jacquard-bac-a-sable and jacquard-journal "Up"
   git -C jacquard rev-parse HEAD                               # equals CORE_REF in CORE_VERSION
   ```
8. **Phone access (optional):** `tailscale serve --bg --https=8444 http://127.0.0.1:7777` on the server, then add the `*.ts.net:8444` host to `jacquard/config/local.yaml › jacquard › hotes_autorises`.

## Update

```bash
git pull && ./update.sh
```

`update.sh` refuses to run if `./jacquard` has local changes: show them to the person (`git -C jacquard status`) instead of discarding them.

## Common problems

| Symptom | Cause and fix |
|---|---|
| `git: not found` on the NAS | install git from the package center (or the Entware/opkg package) |
| `permission denied` on the Docker socket | run as a user of the `docker` group (or `administrators` on some NAS), or with `sudo` if that is how the NAS works |
| files created as root, write errors | `PUID`/`PGID` in `jacquard/deploy/docker/.env` must be the owner of `DATA_DIR` (`id -u`, `id -g` of that user) |
| a service shows "not reachable" | `SERVICES_HOST` wrong, or the service's port is not published; test with `curl http://$SERVICES_HOST:<port>` from the server |
| Jacquard gone after a NAS reboot | Docker not set to start at boot, or the containers created outside the NAS's Docker app: see [docs/nas.md](docs/nas.md) |
| everything else | the core's [AGENTS.md](https://github.com/SHuttooo/jacquard/blob/main/AGENTS.md#common-problems) |
