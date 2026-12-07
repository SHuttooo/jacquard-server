#!/bin/sh
# Jacquard, home-server edition: installs the Jacquard core (pinned in CORE_VERSION) next to this file and starts it
# with the home-server extras (self-hosted services, Docker lab). Safe to re-run: it never replaces your data.
#   ./install.sh              prepare, then build and start
#   ./install.sh --preparer   prepare only (files, tokens, folders), start nothing
set -eu
ICI=$(cd "$(dirname "$0")" && pwd)
cd "$ICI"

ok()   { printf '  \033[32m✓\033[0m %s\n' "$1"; }
info() { printf '  · %s\n' "$1"; }
stop() { printf '  \033[31m✗\033[0m %s\n' "$1" >&2; exit 1; }
jeton() { if command -v openssl >/dev/null 2>&1; then openssl rand -hex 24; else head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n'; fi; }
# set KEY=VALUE in an env file (replaces the line, or appends it)
poser() {
  if grep -q "^$2=" "$1"; then sed -i.bak "s|^$2=.*|$2=$3|" "$1" && rm -f "$1.bak"; else printf '%s=%s\n' "$2" "$3" >> "$1"; fi
}
absolu() { case "$1" in /*) printf '%s' "$1" ;; *) mkdir -p "$1" && (cd "$1" && pwd) ;; esac; }

echo "Jacquard (home-server edition): installing in $ICI"

# 1. Settings of this edition
if [ ! -f homelab.env ]; then
  cp homelab.env.example homelab.env; chmod 600 homelab.env
  ok "homelab.env created: edit it (data folder, time zone, services), then run ./install.sh again"; exit 0
fi
# shellcheck disable=SC1091
. ./CORE_VERSION
# shellcheck disable=SC1091
. ./homelab.env

# 2. The core, at the pinned version
command -v git >/dev/null 2>&1 || stop "git not found: install git (on a NAS: through its package center, or use the Docker image alpine/git)."
CORE="${JACQUARD_CORE_DIR:-$ICI/jacquard}"
if [ ! -d "$CORE/.git" ]; then
  info "downloading the Jacquard core ($CORE_REPO)…"
  git clone --quiet "$CORE_REPO" "$CORE" || stop "could not clone $CORE_REPO"
  git -C "$CORE" -c advice.detachedHead=false checkout --quiet "$CORE_REF" || stop "version $CORE_REF not found in the core"
  ok "core installed in $CORE at $(git -C "$CORE" rev-parse --short HEAD)"
else
  info "core already in $CORE ($(git -C "$CORE" rev-parse --short HEAD)): kept. To change version: ./update.sh"
fi

# 3. Secret files of the home-server extras (outside every repository, read-only in the containers)
mkdir -p secrets-services && chmod 700 secrets-services
[ -s secrets-services/services.json ] || { printf '{}\n' > secrets-services/services.json; chmod 600 secrets-services/services.json; }
[ -s secrets-services/docker-guardian-token ] || { jeton > secrets-services/docker-guardian-token; chmod 600 secrets-services/docker-guardian-token; }
ok "secrets-services/ (add your service keys to services.json, see docs/services.md)"

# 4. The core's settings file, filled from homelab.env (homelab.env stays the one to edit)
ENVF="$CORE/deploy/docker/.env"
if [ ! -f "$ENVF" ]; then
  sed -e "s/^PUID=.*/PUID=$(id -u)/" -e "s/^PGID=.*/PGID=$(id -g)/" -e "s/^BAC_JETON=.*/BAC_JETON=$(jeton)/" \
    "$CORE/deploy/docker/env.exemple" > "$ENVF"
  chmod 600 "$ENVF"
fi
poser "$ENVF" DOSSIER_DONNEES "$(absolu "${DATA_DIR:-./donnees}")"
poser "$ENVF" TZ "${TZ:-UTC}"
poser "$ENVF" MEMOIRE "${MEMORY:-4g}"
poser "$ENVF" PROCESSEURS "${CPUS:-2}"
poser "$ENVF" NAVIGATEUR "${BROWSER:-0}"
poser "$ENVF" DICTEE "${DICTATION:-0}"
poser "$ENVF" JACQUARD_HOMELAB "$ICI"
poser "$ENVF" JACQUARD_CORE "$CORE"
poser "$ENVF" SERVICES_HOST "${SERVICES_HOST:-}"
poser "$ENVF" DOCKER_LAB_IP "${DOCKER_LAB_IP:-127.0.0.1}"
if [ -n "${DOCKER_LAB_DIR:-}" ]; then
  poser "$ENVF" DOCKER_LAB_DIR "$(absolu "$DOCKER_LAB_DIR")"
  poser "$ENVF" COMPOSE_PROFILES docker-lab
  ok "Docker lab on (containers jacquard-lab-*, folder $DOCKER_LAB_DIR)"
else
  poser "$ENVF" DOCKER_LAB_DIR ""
  poser "$ENVF" COMPOSE_PROFILES ""
  info "Docker lab off (set DOCKER_LAB_DIR in homelab.env to turn it on)"
fi
[ -n "${SERVICES_HOST:-}" ] && ok "self-hosted services expected at $SERVICES_HOST" || info "self-hosted services off (SERVICES_HOST empty)"
ok "core settings written to $ENVF"

# 5. The core's own installer does the rest (folders, account, audit log, build, start), with our compose layer
JACQUARD_COMPOSE_EXTRA="$ICI/compose.homelab.yml" sh "$CORE/scripts/installer.sh" "$@"
