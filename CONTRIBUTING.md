# Contributing

- **Code** (agents, guard, interface, tools): contribute to the core, [jacquard](https://github.com/SHuttooo/jacquard). This repository holds no copy of it.
- **Here**: install and update scripts, the compose layer, NAS guides, service presets. A report "it works on my NAS model" (with the system version) is a welcome contribution.
- Same rules as the core: contributor agreement (CLA), see the core's [CONTRIBUTING.md](https://github.com/SHuttooo/jacquard/blob/main/CONTRIBUTING.md).
- Before sending a change to `install.sh` or `compose.homelab.yml`, check it with `sh -n install.sh` and `docker compose -f jacquard/deploy/docker/docker-compose.yml -f compose.homelab.yml config`.
