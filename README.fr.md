<p align="center"><img src="docs/images/logo.png" width="96" alt=""></p>

<h1 align="center">Jacquard · édition serveur maison</h1>

<p align="center"><b>Ton harnais d'agents IA auto-hébergé, allumé en permanence, sur ton NAS ou ton serveur maison.</b><br>
Joignable depuis le téléphone, relié aux services que tu héberges déjà (photos, documents, médias), sauvegardé avec le reste du NAS.</p>

<p align="center">
<img alt="Licence : AGPL-3.0" src="https://img.shields.io/badge/licence-AGPL--3.0-blue">
<img alt="Version" src="https://img.shields.io/badge/version-1.1.0-5b53d6">
<img alt="Docker" src="https://img.shields.io/badge/Docker-Compose%20v2-2496ed">
<img alt="Runs on" src="https://img.shields.io/badge/runs%20on-NAS%20%C2%B7%20mini%20PC%20%C2%B7%20Linux-2ea44f">
<img alt="Sans clé API" src="https://img.shields.io/badge/cl%C3%A9%20API-inutile-orange">
<img alt="État" src="https://img.shields.io/badge/%C3%A9tat-alpha-lightgrey">
</p>
<p align="center"><a href="README.md">English</a> · <b>Français</b></p>

> **Deux éditions, un seul code.**
> - **Édition serveur maison** (ce dépôt) : Docker sur un NAS, un mini PC ou n'importe quel Linux. Toujours allumé, accès téléphone, services auto-hébergés.
> - **Édition PC seul** : [**jacquard**](https://github.com/SHuttooo/jacquard), une appli de bureau pour Windows ou Linux, rien d'autre à faire tourner. C'est aussi le **cœur** : tout le code est là-bas.
>
> Ce dépôt ne contient aucune copie du code. Il fixe une version testée du cœur ([`CORE_VERSION`](CORE_VERSION)) et ajoute ce dont seul un serveur a besoin.

**Vous découvrez Jacquard ?** Le [guide](https://github.com/SHuttooo/jacquard/blob/main/docs/guide.fr.md) explique à quoi il sert, quelle édition choisir et comment s'en servir.

**Installer avec une IA ?** Donnez-lui ce dépôt et demandez-lui de suivre [AGENTS.md](AGENTS.md). Vous préférez le faire vous-même ? Les étapes sont ci-dessous.

| | **[Jacquard](https://github.com/SHuttooo/jacquard)** | **Jacquard Server** (ce dépôt) |
|---|---|---|
| Tourne sur | votre PC Windows ou Linux | Docker sur un NAS, un mini PC ou un Linux |
| Installation | un installeur | `./install.sh` |
| Disponible | quand l'ordinateur est allumé | tout le temps, aussi depuis le téléphone |
| En plus | | bac à sable, services auto-hébergés, labo Docker |

## Installer

Il faut Docker avec Compose v2, git, 4 Go de mémoire libre et un moteur : abonnement Claude (Claude Code), ChatGPT (Codex) ou Google AI (Antigravity), ou des modèles locaux (LM Studio, Ollama).

```bash
git clone https://github.com/SHuttooo/jacquard-server.git jacquard-server && cd jacquard-server
./install.sh                     # le 1er passage crée homelab.env : le compléter (dossier de données, services), puis relancer
docker exec -it jacquard claude    # se connecter une fois à l'abonnement (ou : codex login --device-auth, agy)
```

Guides par NAS (UGREEN, Synology, TrueNAS, Unraid, Proxmox) : [docs/nas.md](docs/nas.md). Services auto-hébergés : [docs/services.md](docs/services.md). Mise à jour : `git pull && ./update.sh`.

Double licence comme le cœur : [AGPL-3.0](LICENSE), licence commerciale disponible.
