# Self-hosted services

With this edition, Jacquard agents can use the services you already run on your NAS: find a photo in Immich, file a scan in Paperless-ngx, check what is on Jellyfin, ask Jellyseerr or Radarr for a film. Each call goes through the core's `services_nas` tool, under the guard: reading is free; anything that changes something (request a film, add a series, run a workflow) becomes an approval card and only runs when you click it. Deleting media files is never offered.

## Turning it on

1. In `homelab.env`, set `SERVICES_HOST` to the address where your services publish their ports, as the Jacquard container sees it (the NAS's LAN or Tailscale address, e.g. `http://192.168.1.20`).
2. Put one key per service in `secrets-services/services.json` (created empty by `install.sh`, permissions 600):

   ```json
   {
     "immich":      { "cle": "…" },
     "paperless":   { "cle": "…" },
     "jellyfin":    { "cle": "…" },
     "qbittorrent": { "utilisateur": "…", "mot_de_passe": "…" }
   }
   ```

3. Run `./install.sh` again (it restarts Jacquard with the new settings).

A service without a key, or not running, is simply reported as unreachable: nothing breaks.

## Supported services and default ports

| Service | Port | Key |
|---|---|---|
| Immich (photos) | 2283 | API key (Account settings › API keys) |
| Paperless-ngx (documents) | 8000 | token (Profile › Auth token) |
| Jellyfin (films, series) | 8096 | API key (Dashboard › API keys) |
| Jellyseerr (requests) | 5055 | API key (Settings › General) |
| Radarr / Sonarr | 7878 / 8989 | API key (Settings › General) |
| Prowlarr / Bazarr | 9696 / 6767 | API key |
| qBittorrent | 8080 | user name and password |
| Audiobookshelf | 13378 | API token |
| n8n | 5678 | API key |

Ports and the list of services live in the core's `config/services-nas.yaml`; turn a service off there with `actif: false`.

## Keys stay out of reach

The key file is mounted read-only into the Jacquard container as a Compose secret. It is never in git, never in an environment variable, never shown to an agent: the core adds the key to the request itself and never writes it to a log.
