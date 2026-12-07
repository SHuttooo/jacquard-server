# Installing on a NAS or home server

Everything runs in Docker, so any machine with Docker Compose v2 works. The sections below only cover what differs from one system to another: where to put the folders, which user to run as, and how to get a shell.

**Tested so far: UGREEN (UGOS Pro).** The other systems follow the same steps but have not been tried yet; reports are welcome.

## Before you start

- **Shell access** (SSH) to the NAS, as a user that may run `docker`.
- **git**: present on most NAS systems; otherwise `docker run --rm -v "$PWD:/w" -w /w alpine/git clone …`.
- **Memory**: 4 GB free for Jacquard (6 GB is comfortable). The containers have hard limits, so Jacquard cannot starve your other services.
- **Folders**: install this repository on a data volume (not on the system disk), next to your other Docker apps.

| System | Where to install | Your data (`DATA_DIR` in homelab.env) | Notes |
|---|---|---|---|
| UGREEN UGOS Pro | `/volume1/docker/apps/jacquard-server` | `/volume1/<your shared folder>` | Enable SSH in Control Panel › Terminal, and set it to start at boot. Docker comes from the App Center. |
| Synology DSM 7 | `/volume1/docker/jacquard-server` | `/volume1/<shared folder>` | Install Container Manager. Run as a user of the `docker` group, or with `sudo`. |
| TrueNAS SCALE (24.10+) | `/mnt/<pool>/apps/jacquard-server` | `/mnt/<pool>/<dataset>` | Use the shell with Docker Compose; the Apps catalog is not needed. |
| Unraid | `/mnt/user/appdata/jacquard-server` | `/mnt/user/<share>` | Install the Compose Manager plugin, or run the scripts from the terminal. |
| Proxmox | a Debian VM or LXC with Docker | a mounted share | In an LXC, enable nesting (Docker inside) and keep it unprivileged. |
| Any Linux box | `~/jacquard-server` | any folder | Docker Engine + Compose plugin from docker.com. |

`PUID` / `PGID` are set to the user who runs `./install.sh`: run it as the user that owns your data folder.

## Starting at boot

The containers restart by themselves (`restart: unless-stopped`) as soon as Docker is up. Nothing else to do, unless your NAS turns Docker off at night.

## Phone access

Jacquard listens on `127.0.0.1` only. To reach it from your phone, install [Tailscale](https://tailscale.com) on the NAS, then:

```bash
tailscale serve --bg --https=8444 http://127.0.0.1:7777
```

Add the address it prints (`my-nas.my-tailnet.ts.net:8444`) to `jacquard/config/local.yaml › jacquard › hotes_autorises`, open it on the phone and choose "Add to Home screen". Do not open a port to the internet.

## A PC next to the NAS (optional)

A PC with a GPU brings local models (LM Studio, Ollama), fast dictation and the desktop app, which lets Jacquard open a file or run a command on it, only when you ask and always under the guard. See the core's [installation guide](https://github.com/SHuttooo/jacquard/blob/main/docs/installation.md).

## Backups

Back up the whole `jacquard-server/` folder with your usual NAS backup, `jacquard/data/` (database, archive, projects) and `jacquard/journal/` (audit log) above all. `secrets-services/` and `jacquard/comptes/` hold keys and sign-ins: keep them in an encrypted backup only.
